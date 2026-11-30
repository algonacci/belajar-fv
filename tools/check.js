// Compares the real JS program (through adapter.js) with the Bend model
// compiled to JS. This is testing, not proof.
const { spawn } = require("node:child_process");
const fs = require("node:fs");
const os = require("node:os");
const path = require("node:path");
const readline = require("node:readline");
const { pathToFileURL } = require("node:url");
const { runBend } = require("./bend");
const { ROOT } = require("./lessons");

const RANDOM_RUNS = 1000;
const MAX_BEND_NAT = 2 ** 48 - 1; // Nat limit in Bend's JS output
const TIMEOUT_MS = 5000;

async function loadModel(name) {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), "belajar-fv-"));
  try {
    const out = path.join(dir, "model.mjs");
    const { ok, output } = runBend([path.join(ROOT, name, "fv/main.bend"), "-o", out]);
    if (!ok) throw new Error(`Bend could not compile the model:\n${output}`);
    return (await import(pathToFileURL(out))).default;
  } finally {
    fs.rmSync(dir, { recursive: true, force: true });
  }
}

function startAdapter(name, program) {
  const env = { ...process.env };
  if (program) env.PROGRAM = program;
  const child = spawn(process.execPath, [path.join(__dirname, "adapter.js"), name], {
    env,
    stdio: ["pipe", "pipe", "ignore"],
  });
  let pending = null;
  let stopped = null;
  let nextId = 1;
  const finish = (response) => {
    if (!pending) return;
    clearTimeout(pending.timer);
    pending.resolve(response);
    pending = null;
  };
  const broken = (message) => finish({ error: { code: "broken", message } });
  const stop = (message) => {
    stopped ??= message;
    broken(stopped);
  };

  readline.createInterface({ input: child.stdout }).on("line", (line) => {
    let response;
    try {
      response = JSON.parse(line);
    } catch {
      return broken(`not JSON: ${line}`);
    }
    if (response?.id === pending?.id) finish(response);
    else broken("wrong response id");
  });
  child.on("error", (error) => stop(error.message));
  child.on("exit", (code) => stop(`adapter exited with code ${code}`));
  child.stdin.on("error", (error) => stop(error.message));

  return {
    call(input) {
      if (stopped) return Promise.resolve({ error: { code: "broken", message: stopped } });
      return new Promise((resolve) => {
        const id = String(nextId++);
        pending = { id, resolve, timer: setTimeout(() => broken("timeout"), TIMEOUT_MS) };
        child.stdin.write(JSON.stringify({ id, input }) + "\n");
      });
    },
    // SIGKILL also stops a program stuck in a loop.
    close: () => child.kill("SIGKILL"),
  };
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

const isNat = (value) => Number.isSafeInteger(value) && value >= 0;

function* cases(name, lesson, model, seed) {
  const ask = (input) => {
    const result = model[lesson.model](...input);
    return result.$ === "Some" ? result.value : "rejected";
  };

  const fixtures = JSON.parse(fs.readFileSync(path.join(ROOT, name, "fixtures.json"), "utf8"));
  for (const fixture of fixtures) {
    // Bend cannot represent negatives, decimals or strings, so those rely on the fixture alone.
    if (fixture.input.every(isNat) && lesson.largestNumber(...fixture.input) <= MAX_BEND_NAT) {
      const want = ask(fixture.input);
      if (want !== fixture.expect) throw new Error(`fixture "${fixture.name}" disagrees with Bend: ${want}`);
    }
    yield { group: "fixture", input: fixture.input, want: fixture.expect };
  }

  for (let a = 0; a <= lesson.gridMax[0]; a++) {
    for (let b = 0; b <= lesson.gridMax[1]; b++) {
      yield { group: "grid", input: [a, b], want: ask([a, b]) };
    }
  }

  const random = randomFrom(seed);
  for (let i = 0; i < RANDOM_RUNS; i++) {
    const input = lesson.randomMax.map((max) => Math.floor(random() * (max + 1)));
    yield { group: "random", input, want: ask(input) };
  }
}

// status is PASSED, FAILED or INCONCLUSIVE.
async function checkLesson(name, { seed, program } = {}) {
  const lesson = require(path.join(ROOT, name, "lesson.js"));
  const totals = {};
  let firstFailure = null;
  let problem = null;
  let adapter;

  try {
    const model = await loadModel(name);
    adapter = startAdapter(name, program);
    for (const { group, input, want } of cases(name, lesson, model, seed)) {
      const response = await adapter.call(input);
      const rejected = response.error?.code === "rejected";
      if (!rejected && !("output" in response)) {
        problem = { group, input, error: response.error ?? "no output" };
        break;
      }
      const got = rejected ? "rejected" : response.output;
      totals[group] ??= { pass: 0, fail: 0 };
      if (got === want) {
        totals[group].pass++;
      } else {
        totals[group].fail++;
        firstFailure ??= { group, input, want, got };
      }
    }
  } catch (error) {
    problem = { error: error.message };
  } finally {
    adapter?.close();
  }

  const status = firstFailure ? "FAILED" : problem ? "INCONCLUSIVE" : "PASSED";
  return { status, totals, firstFailure, problem };
}

module.exports = { checkLesson };
