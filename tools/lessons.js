const path = require("node:path");

const ROOT = path.join(__dirname, "..");
const LESSONS = ["discount", "withdraw"];

// No argument means every lesson.
function selectedLessons() {
  const name = process.argv[2];
  if (name === undefined) return LESSONS;
  if (LESSONS.includes(name)) return [name];
  console.error(`Unknown lesson "${name}". Choose: ${LESSONS.join(", ")}`);
  process.exit(2);
}

module.exports = { ROOT, LESSONS, selectedLessons };
