// Plants each known bug in a temporary copy of main.js. The comparison must
// report FAILED for every one; INCONCLUSIVE does not count as caught.
const fs = require("node:fs");
const os = require("node:os");
const path = require("node:path");
const { checkLesson } = require("./check");
const { ROOT, selectedLessons } = require("./lessons");

const SEED = 1;

async function main() {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), "belajar-fv-bugs-"));
  try {
    for (const name of selectedLessons()) {
      const { bugs } = require(path.join(ROOT, name, "lesson.js"));
      const source = fs.readFileSync(path.join(ROOT, name, "program/main.js"), "utf8");
      console.log(`== ${name}`);

      // Otherwise every bug would look caught when main.js is already wrong.
      const original = await checkLesson(name, { seed: SEED });
      if (original.status !== "PASSED") {
        console.log(`main.js must pass first, but it is ${original.status}\n`);
        process.exitCode = 1;
        continue;
      }

      for (const [index, bug] of bugs.entries()) {
        if (source.split(bug.from).length !== 2) {
          console.log(`ERROR    ${bug.name}: "${bug.from}" must appear exactly once in main.js`);
          process.exitCode = 1;
          continue;
        }
        const program = path.join(dir, `${name}-${index}.js`);
        fs.writeFileSync(program, source.replace(bug.from, () => bug.to));
        const { status, firstFailure, problem } = await checkLesson(name, { seed: SEED, program });
        const caught = status === "FAILED";
        if (!caught) process.exitCode = 1;
        const detail = firstFailure
          ? `${firstFailure.group} [${firstFailure.input}]: want ${firstFailure.want}, got ${firstFailure.got}`
          : problem ? JSON.stringify(problem) : "";
        console.log(`${caught ? "CAUGHT " : "MISSED "}  ${bug.name} (${status}) ${detail}`);
      }
      console.log();
    }
  } finally {
    fs.rmSync(dir, { recursive: true, force: true });
  }
}

main();
