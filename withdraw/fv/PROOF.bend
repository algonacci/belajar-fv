import Base
import ./main.bend as Account
import ./LAWS.bend as Laws

law add_zero:
  for n: Nat
  {Nat.add(n, 0n) == n : Nat}

def add_zero(n):
  match n:
    case 0n:
      {==}
    case 1n+p:
      %add_zero(p) : {1n+Nat.add(p, 0n) == 1n+_ : Nat}
      {==}

law add_succ:
  for n: Nat
  for -m: Nat
  {Nat.add(n, 1n+m) == 1n+Nat.add(n, m) : Nat}

def add_succ(n, m):
  match n:
    case 0n:
      {==}
    case 1n+p:
      %add_succ(p, m) : {1n+Nat.add(p, 1n+m) == 1n+_ : Nat}
      {==}

def IsTrue(b: Bool) -> Type:
  match b:
    case True{}:
      Unit
    case False{}:
      Empty

law false_not_true:
  for e: {False{} == True{} : Bool}
  Empty

def false_not_true(e):
  %Equal.sym(Bool, False{}, True{}, e) : IsTrue(_)
  Unit{}

law sub_add:
  for +a: Nat
  for +b: Nat
  for e: {Nat.is_le(b, a) == True{} : Bool}
  {Nat.add(Nat.sub(a, b), b) == a : Nat}

def sub_add(a, b, e):
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+bp:
      Empty.absurd({Nat.add(0n, 1n+bp) == 0n : Nat}, false_not_true(e))
    case 1n+ap 0n:
      add_zero(1n+ap)
    case 1n+ap 1n+bp:
      %Equal.sym(Nat, Nat.add(Nat.sub(ap, bp), 1n+bp), 1n+Nat.add(Nat.sub(ap, bp), bp), add_succ(Nat.sub(ap, bp), bp)) : {_ == 1n+ap : Nat}
      %Equal.sym(Nat, Nat.add(Nat.sub(ap, bp), bp), ap, sub_add(ap, bp, e)) : {1n+_ == 1n+ap : Nat}
      {==}

# balance < amount means amount <= balance is false.
law lt_not_le:
  for a: Nat
  for b: Nat
  for e: {Nat.is_lt(a, b) == True{} : Bool}
  {Nat.is_le(b, a) == False{} : Bool}

def lt_not_le(a, b, e):
  match a b:
    case 0n 0n:
      Empty.absurd({Nat.is_le(0n, 0n) == False{} : Bool}, false_not_true(e))
    case 0n 1n+bp:
      {==}
    case 1n+ap 0n:
      Empty.absurd({Nat.is_le(0n, 1n+ap) == False{} : Bool}, false_not_true(e))
    case 1n+ap 1n+bp:
      lt_not_le(ap, bp, e)

def value_or_zero(result: Maybe<&2, Nat>) -> Nat:
  match result:
    case Some{n}:
      n
    case None{}:
      0n

def accepted(result: Maybe<&2, Nat>) -> Bool:
  match result:
    case Some{n}:
      True{}
    case None{}:
      False{}

# match cannot inspect Nat.is_le(amount, balance) directly, so it is passed in as ok.
law conserves_when:
  for ok: Bool
  for +balance: Nat
  for +amount: Nat
  for +remaining: Nat
  for same: {Nat.is_le(amount, balance) == ok : Bool}
  for result: {Account.checked(ok, balance, amount) == Some{remaining} : Maybe<&2, Nat>}
  {Nat.add(remaining, amount) == balance : Nat}

def conserves_when(ok, balance, amount, remaining, same, result):
  match ok:
    case True{}:
      %Equal.cong(Maybe<&2, Nat>, Nat, r => value_or_zero(r), Some{Nat.sub(balance, amount)}, Some{remaining}, result) : {Nat.add(_, amount) == balance : Nat}
      sub_add(balance, amount, same)
    case False{}:
      Empty.absurd({Nat.add(remaining, amount) == balance : Nat}, false_not_true(Equal.cong(Maybe<&2, Nat>, Bool, r => accepted(r), None{}, Some{remaining}, result)))

law accepted_result:
  for balance: Nat
  for amount: Nat
  for enough: {Nat.is_le(amount, balance) == True{} : Bool}
  {Account.withdraw(balance, amount) == Some{Nat.sub(balance, amount)} : Maybe<&2, Nat>}

def accepted_result(balance, amount, enough):
  %Equal.sym(Bool, Nat.is_le(amount, balance), True{}, enough) : {Account.checked(_, balance, amount) == Some{Nat.sub(balance, amount)} : Maybe<&2, Nat>}
  {==}

def Laws.accepts_enough_balance(balance, amount, enough):
  (Nat.sub(balance, amount), accepted_result(balance, amount, enough))

def Laws.rejects_insufficient_balance(balance, amount, insufficient):
  %Equal.sym(Bool, Nat.is_le(amount, balance), False{}, lt_not_le(balance, amount, insufficient)) : {Account.checked(_, balance, amount) == None{} : Maybe<&2, Nat>}
  {==}

def Laws.conserves_balance(balance, amount, remaining, accepted):
  conserves_when(Nat.is_le(amount, balance), balance, amount, remaining, {==}, accepted)
