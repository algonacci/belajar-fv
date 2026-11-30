const { checkLesson } = require("./check");
const { selectedLessons } = require("./lessons");

const EXIT = { PASSED: 0, FAILED: 1, INCONCLUSIVE: 2 };

async function main() {
  const seed = process.env.SEED === undefined ? Date.now() >>> 0 : Number(process.env.SEED);
  if (!Number.isSafeInteger(seed)) {
    console.error("SEED must be an integer");
    process.exitCode = 2;
    return;
  }

  const statuses = [];
  for (const name of selectedLessons()) {
    const { status, totals, firstFailure, problem } = await checkLesson(name, { seed });
    console.log(`== ${name}`);
    console.table(totals);
    if (firstFailure) console.log("first failure:", JSON.stringify(firstFailure));
    if (problem) console.log("stopped:", JSON.stringify(problem));
    console.log(status === "PASSED" ? "PASSED (tested, not proven)\n" : `${status}\n`);
    statuses.push(status);
  }
  console.log(`seed: ${seed}`);
  const worst = ["FAILED", "INCONCLUSIVE"].find((status) => statuses.includes(status));
  process.exitCode = EXIT[worst ?? "PASSED"];
}

main();
