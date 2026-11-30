function calculateDiscount(price, discount) {
  // Preconditions
  if (!Number.isSafeInteger(price) || price < 0) {
    throw new Error("Invalid price");
  }

  if (!Number.isSafeInteger(discount) || discount < 0 || discount > 100) {
    throw new Error("Invalid discount");
  }

  // JS numbers lose precision past MAX_SAFE_INTEGER; Bend's Nat does not.
  if (!Number.isSafeInteger(price * discount)) {
    throw new Error("Price too large");
  }

  const amount = Math.floor((price * discount) / 100);
  const finalPrice = price - amount;

  // Postcondition (law rounds_down)
  const remainder = price * discount - amount * 100;
  console.assert(remainder >= 0 && remainder < 100);

  // Invariants (laws never_exceeds_price and conserves_price)
  console.assert(finalPrice >= 0 && finalPrice <= price);
  console.assert(finalPrice + amount === price);

  return finalPrice;
}

// Examples run only with `node main.js`, not when the adapter loads this file.
if (require.main === module) {
  console.log(calculateDiscount(100000, 20));
  // 80000

  console.assert(calculateDiscount(100000, 20) === 80000);
  console.assert(calculateDiscount(50000, 0) === 50000);
  console.assert(calculateDiscount(50000, 100) === 0);
  console.assert(calculateDiscount(999, 10) === 900);
}

module.exports = { calculateDiscount };
