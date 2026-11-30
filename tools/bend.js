const { spawnSync } = require("node:child_process");
const fs = require("node:fs");
const os = require("node:os");
const path = require("node:path");

function findBend() {
  if (process.env.BEND) return process.env.BEND;
  const installed = path.join(os.homedir(), ".bend/bin/bend");
  return fs.existsSync(installed) ? installed : "bend";
}

function runBend(args) {
  const result = spawnSync(findBend(), args, {
    encoding: "utf8",
    env: { ...process.env, BEND_NO_TELEMETRY: "1" },
  });
  if (result.error) throw new Error(`cannot run Bend (${result.error.message}); see README for setup`);
  return { ok: result.status === 0, output: `${result.stdout}${result.stderr}`.trim() };
}

module.exports = { runBend };
