import Base
import ./main.bend as Discount

# Precondition: 0..100 is accepted. Nat already rules out negative inputs.
law accepts_valid:
  for price: Nat
  for discount: Nat
  for valid: {Nat.is_le(discount, 100n) == True{} : Bool}
  {Discount.calculate_discount(price, discount) == Some{Discount.final_price(price, discount)} : Maybe<&2, Nat>}

# Precondition: 101 and above is rejected.
law rejects_invalid:
  for price: Nat
  for extra: Nat
  {Discount.calculate_discount(price, 101n+extra) == None{} : Maybe<&2, Nat>}

# Postcondition: a 0% discount keeps the price.
law zero_discount:
  for +price: Nat
  {Discount.calculate_discount(price, 0n) == Some{price} : Maybe<&2, Nat>}

# Postcondition: a 100% discount makes it free.
law full_discount:
  for +price: Nat
  {Discount.calculate_discount(price, 100n) == Some{0n} : Maybe<&2, Nat>}

# Invariant: the final price never exceeds the original price.
law never_exceeds_price:
  for +price: Nat
  for +discount: Nat
  {Nat.is_le(Discount.final_price(price, discount), price) == True{} : Bool}

# Postcondition: the amount is price * discount / 100, rounded down.
# A remainder below 100 leaves only one possible amount.
law rounds_down:
  for +price: Nat
  for +discount: Nat
  exs remainder: Nat
  {Nat.mul(price, discount) == Nat.add(remainder, Nat.mul(Discount.discount_amount(price, discount), 100n)) : Nat} & {Nat.is_lt(remainder, 100n) == True{} : Bool}

# Invariant: nothing is lost, so final price + discount = original price.
# Together with rounds_down, this fixes the final price for every valid discount.
law conserves_price:
  for +price: Nat
  for +discount: Nat
  for valid: {Nat.is_le(discount, 100n) == True{} : Bool}
  {Nat.add(Discount.final_price(price, discount), Discount.discount_amount(price, discount)) == price : Nat}

# Invariant: a bigger discount never makes the final price higher.
law bigger_discount_never_costs_more:
  for +price: Nat
  for +small: Nat
  for +big: Nat
  for ordered: {Nat.is_le(small, big) == True{} : Bool}
  {Nat.is_le(Discount.final_price(price, big), Discount.final_price(price, small)) == True{} : Bool}

# Assertion: one concrete case.
law twenty_percent_of_100:
  {Discount.calculate_discount(100n, 20n) == Some{80n} : Maybe<&2, Nat>}
