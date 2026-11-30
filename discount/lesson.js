module.exports = {
  program: "calculateDiscount",
  model: "calculate_discount",
  inputs: ["price", "discount"],
  rejections: ["Invalid price", "Invalid discount", "Price too large"],
  gridMax: [300, 105],
  randomMax: [1_000_000_000_000, 105],
  // The largest number the Bend model calculates for this input.
  largestNumber: (price, discount) => Math.max(price, discount, price * discount),
  bugs: [
    { name: "dibulatkan ke atas", from: "Math.floor(", to: "Math.ceil(" },
    { name: "diskon 101% diterima", from: "discount > 100", to: "discount > 101" },
    { name: "harga negatif diterima", from: " || price < 0", to: "" },
    { name: "harga desimal diterima", from: "!Number.isSafeInteger(price) || ", to: "" },
    {
      name: "salah hanya di harga besar",
      from: "return finalPrice;",
      to: "return price > 1000000 ? finalPrice + 1 : finalPrice;",
    },
    {
      name: "cheat",
      from: "return finalPrice;",
      to: "return discount === 100 ? 0 : price === 100 && discount === 20 ? 80 : price;",
    },
  ],
};
