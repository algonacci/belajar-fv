import Base

def discount_amount(price: Nat, +discount: Nat) -> Nat:
  Nat.div(Nat.mul(price, discount), 100n)

def final_price(+price: Nat, +discount: Nat) -> Nat:
  Nat.sub(price, discount_amount(price, discount))

def checked(valid: Bool, price: Nat, discount: Nat) -> Maybe<&2, Nat>:
  match valid:
    case True{}:
      Some{final_price(price, discount)}
    case False{}:
      None{}

def calculate_discount(price: Nat, +discount: Nat) -> Maybe<&2, Nat>:
  checked(Nat.is_le(discount, 100n), price, discount)

def show(result: Maybe<&2, Nat>) -> String:
  match result:
    case Some{price}:
      Nat.show(price)
    case None{}:
      "Invalid discount"

def main() -> IO(Unit):
  do IO<Unit>:
    IO.print(show(calculate_discount(100000n, 20n)))
    IO.print(show(calculate_discount(50000n, 0n)))
    IO.print(show(calculate_discount(50000n, 100n)))
    IO.print(show(calculate_discount(100000n, 101n)))
