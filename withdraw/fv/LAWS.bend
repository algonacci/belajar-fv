import Base
import ./main.bend as Account

# Precondition: a withdrawal within the balance must be accepted.
law accepts_enough_balance:
  for +balance: Nat
  for +amount: Nat
  for enough: {Nat.is_le(amount, balance) == True{} : Bool}
  exs remaining: Nat
  {Account.withdraw(balance, amount) == Some{remaining} : Maybe<&2, Nat>}

# Precondition: a withdrawal above the balance must be rejected.
law rejects_insufficient_balance:
  for +balance: Nat
  for +amount: Nat
  for insufficient: {Nat.is_lt(balance, amount) == True{} : Bool}
  {Account.withdraw(balance, amount) == None{} : Maybe<&2, Nat>}

# Invariant: if accepted, no money appears or disappears.
law conserves_balance:
  for +balance: Nat
  for +amount: Nat
  for +remaining: Nat
  for accepted: {Account.withdraw(balance, amount) == Some{remaining} : Maybe<&2, Nat>}
  {Nat.add(remaining, amount) == balance : Nat}
