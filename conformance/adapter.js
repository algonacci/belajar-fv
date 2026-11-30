// Translates JSON lines on stdin/stdout to calls to the real program.
// It must not calculate or judge anything itself.
const path = require("node:path");
const readline = require("node:readline");

const PROGRAM = path.resolve(process.env.PROGRAM || path.join(__dirname, "../program/main.js"));
const REJECTIONS = ["Invalid price", "Invalid discount", "Price too large"];

// main.js prints its example when loaded; stdout is reserved for responses.
console.log = (...args) => console.error(...args);

let calculateDiscount;
let loadError;
try {
  ({ calculateDiscount } = require(PROGRAM));
  if (typeof calculateDiscount !== "function") loadError = "calculateDiscount is not exported";
} catch (error) {
  loadError = error.message;
}

function answer({ id, op, input }) {
  if (op !== "discount.calculate") return { id, error: { code: "unsupported", message: op } };
  if (loadError) return { id, error: { code: "unavailable", message: loadError } };
  try {
    return { id, output: { final_price: calculateDiscount(input.price, input.discount) } };
  } catch (error) {
    const code = REJECTIONS.includes(error.message) ? "rejected" : "adapter_error";
    return { id, error: { code, message: error.message } };
  }
}

readline.createInterface({ input: process.stdin }).on("line", (line) => {
  process.stdout.write(JSON.stringify(answer(JSON.parse(line))) + "\n");
});
