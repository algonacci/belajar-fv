// Compares the real JS program (through adapter.js) with the Bend model
// compiled to JS. This is testing, not proof.
const { execFileSync, spawn } = require("node:child_process");
const fs = require("node:fs");
const os = require("node:os");
const path = require("node:path");
const readline = require("node:readline");
const { pathToFileURL } = require("node:url");

const RUNS = 1000;
const MAX_PRICE = 1_000_000_000_000;
const MAX_BEND_NAT = 2 ** 48 - 1; // Nat limit in Bend's JS output
const TIMEOUT_MS = 5000;
const seed = process.env.SEED === undefined ? Date.now() >>> 0 : Number(process.env.SEED);

function findBend() {
  if (process.env.BEND) return process.env.BEND;
  const installed = path.join(os.homedir(), ".bend/bin/bend");
  return fs.existsSync(installed) ? installed : "bend";
}

async function loadModel() {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), "belajar-fv-"));
  try {
    const out = path.join(dir, "model.mjs");
    execFileSync(findBend(), [path.join(__dirname, "../fv/main.bend"), "-o", out], {
      env: { ...process.env, BEND_NO_TELEMETRY: "1" },
      stdio: ["ignore", "ignore", "inherit"],
    });
    return (await import(pathToFileURL(out))).default;
  } finally {
    fs.rmSync(dir, { recursive: true, force: true });
  }
}

function startAdapter() {
  const child = spawn(process.execPath, [path.join(__dirname, "adapter.js")], {
    stdio: ["pipe", "pipe", "ignore"],
  });
  let pending = null;
  let nextId = 1;
  const finish = (response) => {
    if (!pending) return;
    clearTimeout(pending.timer);
    pending.resolve(response);
    pending = null;
  };
  const broken = (message) => finish({ error: { code: "broken", message } });

  readline.createInterface({ input: child.stdout }).on("line", (line) => {
    try {
      const response = JSON.parse(line);
      if (response.id === pending?.id) finish(response);
      else broken("wrong response id");
    } catch {
      broken(`not JSON: ${line}`);
    }
  });
  child.on("exit", (code) => broken(`adapter exited with code ${code}`));
  child.stdin.on("error", (error) => broken(error.message));

  return {
    call(input) {
      return new Promise((resolve) => {
        const id = String(nextId++);
        pending = { id, resolve, timer: setTimeout(() => broken("timeout"), TIMEOUT_MS) };
        child.stdin.write(JSON.stringify({ id, op: "discount.calculate", input }) + "\n");
      });
    },
    close: () => child.kill(),
  };
}

const isNat = (value) => Number.isSafeInteger(value) && value >= 0;

function modelAnswer(model, { price, discount }) {
  const result = model.calculate_discount(price, discount);
  return result.$ === "Some" ? { final_price: result.value } : "rejected";
}

function programAnswer(response) {
  if (response.output) return response.output;
  if (response.error?.code === "rejected") return "rejected";
  return null;
}

// Same seed, same inputs, so a failure can be reproduced.
function randomFrom(state) {
  return () => {
    state = (state + 0x6d2b79f5) | 0;
    let t = Math.imul(state ^ (state >>> 15), 1 | state);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 2 ** 32;
  };
}

function* cases(model) {
  for (const { name, input, expect } of JSON.parse(fs.readFileSync(path.join(__dirname, "fixtures.json"), "utf8"))) {
    // Bend cannot represent negatives, decimals or strings, so those rely on the fixture alone.
    if (isNat(input.price) && isNat(input.discount) && input.price * input.discount <= MAX_BEND_NAT) {
      const want = modelAnswer(model, input);
      if (JSON.stringify(want) !== JSON.stringify(expect)) {
        throw new Error(`fixture "${name}" disagrees with Bend: ${JSON.stringify(want)}`);
      }
    }
    yield { group: "fixture", input, want: expect };
  }

  for (let price = 0; price <= 300; price++) {
    for (let discount = 0; discount <= 105; discount++) {
      const input = { price, discount };
      yield { group: "grid", input, want: modelAnswer(model, input) };
    }
  }

  const random = randomFrom(seed);
  for (let i = 0; i < RUNS; i++) {
    const input = { price: Math.floor(random() * (MAX_PRICE + 1)), discount: Math.floor(random() * 106) };
    yield { group: "random", input, want: modelAnswer(model, input) };
  }
}

async function main() {
  const model = await loadModel();
  const adapter = startAdapter();
  const totals = {};
  let firstFailure = null;
  let inconclusive = null;

  try {
    for (const { group, input, want } of cases(model)) {
      const response = await adapter.call(input);
      const got = programAnswer(response);
      if (got === null) {
        inconclusive = { group, input, error: response.error ?? "no output or error" };
        break;
      }
      totals[group] ??= { pass: 0, fail: 0 };
      if (JSON.stringify(got) === JSON.stringify(want)) {
        totals[group].pass++;
      } else {
        totals[group].fail++;
        firstFailure ??= { group, input, want, got };
      }
    }
  } finally {
    adapter.close();
  }

  console.table(totals);
  console.log(`seed: ${seed}`);
  if (firstFailure) console.log("first failure:", JSON.stringify(firstFailure));
  if (inconclusive) console.log("stopped at:", JSON.stringify(inconclusive));
  console.log(firstFailure ? "FAILED" : inconclusive ? "INCONCLUSIVE" : "PASSED (tested, not proven)");
  process.exitCode = firstFailure ? 1 : inconclusive ? 2 : 0;
}

main().catch((error) => {
  console.error(`INCONCLUSIVE: ${error.message}`);
  process.exitCode = 2;
});
