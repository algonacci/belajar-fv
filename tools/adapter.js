// Translates JSON lines on stdin/stdout to calls to the real program.
// It must not calculate or judge anything itself.
const path = require("node:path");
const readline = require("node:readline");
const { ROOT, LESSONS } = require("./lessons");

const name = process.argv[2];
if (!LESSONS.includes(name)) {
  console.error(`usage: node tools/adapter.js <${LESSONS.join("|")}>`);
  process.exit(2);
}
const lesson = require(path.join(ROOT, name, "lesson.js"));
const PROGRAM = path.resolve(process.env.PROGRAM || path.join(ROOT, name, "program/main.js"));

// stdout is reserved for responses, so anything the program logs goes to stderr.
console.log = (...args) => console.error(...args);

let run;
let loadError;
try {
  run = require(PROGRAM)[lesson.program];
  if (typeof run !== "function") loadError = `${lesson.program} is not exported`;
} catch (error) {
  loadError = error.message;
}

function answer({ id, input }) {
  if (loadError) return { id, error: { code: "unavailable", message: loadError } };
  try {
    return { id, output: run(...input) };
  } catch (error) {
    const code = lesson.rejections.includes(error.message) ? "rejected" : "adapter_error";
    return { id, error: { code, message: error.message } };
  }
}

readline.createInterface({ input: process.stdin }).on("line", (line) => {
  process.stdout.write(JSON.stringify(answer(JSON.parse(line))) + "\n");
});
