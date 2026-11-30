import Base

def checked(enough: Bool, balance: Nat, amount: Nat) -> Maybe<&2, Nat>:
  match enough:
    case True{}:
      Some{Nat.sub(balance, amount)}
    case False{}:
      None{}

def withdraw(+balance: Nat, +amount: Nat) -> Maybe<&2, Nat>:
  checked(Nat.is_le(amount, balance), balance, amount)

def show(result: Maybe<&2, Nat>) -> String:
  match result:
    case Some{remaining}:
      Nat.show(remaining)
    case None{}:
      "Insufficient balance"

def main() -> IO(Unit):
  do IO<Unit>:
    IO.print(show(withdraw(100000n, 30000n)))
    IO.print(show(withdraw(100000n, 100000n)))
    IO.print(show(withdraw(100000n, 100001n)))
