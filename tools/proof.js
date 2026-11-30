// Checks every law in a lesson against the Bend model.
const path = require("node:path");
const { runBend } = require("./bend");
const { ROOT, selectedLessons } = require("./lessons");

try {
  for (const name of selectedLessons()) {
    const { ok, output } = runBend([path.join(ROOT, name, "fv/PROOF.bend")]);
    console.log(`== ${name}\n${output}\n`);
    if (!ok || !output.includes("ALL PROOFS CHECK")) process.exitCode = 1;
  }
} catch (error) {
  console.error(`INCONCLUSIVE: ${error.message}`);
  process.exitCode = 2;
}
