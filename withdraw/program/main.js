function withdraw(balance, amount) {
  // Preconditions
  if (!Number.isSafeInteger(balance) || balance < 0) {
    throw new Error("Invalid balance");
  }

  if (!Number.isSafeInteger(amount) || amount < 0) {
    throw new Error("Invalid amount");
  }

  if (amount > balance) {
    throw new Error("Insufficient balance");
  }

  const remaining = balance - amount;

  // Invariant (law conserves_balance)
  console.assert(remaining + amount === balance);

  return remaining;
}

// Examples run only with `node main.js`, not when the adapter loads this file.
if (require.main === module) {
  console.log(withdraw(100000, 30000));
  // 70000

  console.assert(withdraw(100000, 30000) === 70000);
  console.assert(withdraw(100000, 100000) === 0);
  console.assert(withdraw(100000, 0) === 100000);
}

module.exports = { withdraw };
