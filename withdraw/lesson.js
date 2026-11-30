module.exports = {
  program: "withdraw",
  model: "withdraw",
  inputs: ["balance", "amount"],
  rejections: ["Invalid balance", "Invalid amount", "Insufficient balance"],
  gridMax: [150, 150],
  randomMax: [1_000_000_000_000, 1_000_000_000_000],
  // The largest number the Bend model calculates for this input.
  largestNumber: (balance, amount) => Math.max(balance, amount),
  bugs: [
    { name: "saldo pas ditolak", from: "amount > balance", to: "amount >= balance" },
    { name: "saldo kurang diterima", from: "amount > balance", to: "false" },
    { name: "saldo tidak berkurang", from: "return remaining;", to: "return balance;" },
    { name: "selalu ditolak", from: "amount > balance", to: "true" },
    { name: "penarikan negatif diterima", from: " || amount < 0", to: "" },
    {
      name: "salah hanya di saldo besar",
      from: "return remaining;",
      to: "return balance > 1000000 ? remaining + 1 : remaining;",
    },
  ],
};
