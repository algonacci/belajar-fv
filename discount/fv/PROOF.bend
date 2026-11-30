import Base
import ./main.bend as Discount
import ./LAWS.bend as Laws

law mul_zero:
  for n: Nat
  {Nat.mul(n, 0n) == 0n : Nat}

def mul_zero(n):
  match n:
    case 0n:
      {==}
    case 1n+p:
      mul_zero(p)

law sub_zero:
  for n: Nat
  {Nat.sub(n, 0n) == n : Nat}

def sub_zero(n):
  match n:
    case 0n:
      {==}
    case 1n+p:
      {==}

law sub_self:
  for n: Nat
  {Nat.sub(n, n) == 0n : Nat}

def sub_self(n):
  match n:
    case 0n:
      {==}
    case 1n+p:
      sub_self(p)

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

def quotient(n: Nat, d: Nat) -> Nat:
  Pair.fst(Nat, Nat, Nat.divmod.go(n, 99n, d, 0n))

# Generalized over d, the quotient so far: each 100 consumed adds one to it.
law div_mul_go:
  for +n: Nat
  for -d: Nat
  {quotient(Nat.mul(n, 100n), d) == Nat.add(n, d) : Nat}

def div_mul_go(n, d):
  match n:
    case 0n:
      {==}
    case 1n+p:
      %add_succ(p, d) : {quotient(Nat.mul(p, 100n), 1n+d) == _ : Nat}
      div_mul_go(p, 1n+d)

law div_mul:
  for +n: Nat
  {Nat.div(Nat.mul(n, 100n), 100n) == n : Nat}

def div_mul(n):
  %add_zero(n) : {Nat.div(Nat.mul(n, 100n), 100n) == _ : Nat}
  div_mul_go(n, 0n)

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

law le_step:
  for a: Nat
  for b: Nat
  for e: {Nat.is_le(a, b) == True{} : Bool}
  {Nat.is_le(a, 1n+b) == True{} : Bool}

def le_step(a, b, e):
  match a b:
    case 0n _:
      {==}
    case 1n+ap 0n:
      Empty.absurd({Nat.is_le(1n+ap, 1n) == True{} : Bool}, false_not_true(e))
    case 1n+ap 1n+bp:
      le_step(ap, bp, e)

law le_refl:
  for n: Nat
  {Nat.is_le(n, n) == True{} : Bool}

def le_refl(n):
  match n:
    case 0n:
      {==}
    case 1n+p:
      le_refl(p)

law sub_le:
  for +a: Nat
  for +b: Nat
  {Nat.is_le(Nat.sub(a, b), a) == True{} : Bool}

def sub_le(a, b):
  match a b:
    case 0n _:
      {==}
    case 1n+ap 0n:
      le_refl(ap)
    case 1n+ap 1n+bp:
      le_step(Nat.sub(ap, bp), ap, sub_le(ap, bp))

law lt_add:
  for r: Nat
  for +m: Nat
  {Nat.is_lt(r, 1n+Nat.add(m, r)) == True{} : Bool}

def lt_add(r, m):
  match r:
    case 0n:
      {==}
    case 1n+ +q:
      %Equal.sym(Nat, Nat.add(m, 1n+q), 1n+Nat.add(m, q), add_succ(m, q)) : {Nat.is_lt(q, _) == True{} : Bool}
      lt_add(q, m)

def go_q(n: Nat, m: Nat, d: Nat, r: Nat) -> Nat:
  Pair.fst(Nat, Nat, Nat.divmod.go(n, m, d, r))

def go_r(n: Nat, m: Nat, d: Nat, r: Nat) -> Nat:
  Pair.snd(Nat, Nat, Nat.divmod.go(n, m, d, r))

# divmod.go keeps m + r = 99, where m counts down to the next quotient step.
law step_inv:
  for +m: Nat
  for -r: Nat
  for e: {Nat.add(1n+m, r) == 99n : Nat}
  {Nat.add(m, 1n+r) == 99n : Nat}

def step_inv(m, r, e):
  %Equal.sym(Nat, Nat.add(m, 1n+r), 1n+Nat.add(m, r), add_succ(m, r)) : {_ == 99n : Nat}
  e

law wrap_inv:
  for +r: Nat
  for e: {r == 99n : Nat}
  {Nat.add(r, 0n) == 99n : Nat}

def wrap_inv(r, e):
  %Equal.sym(Nat, Nat.add(r, 0n), r, add_zero(r)) : {_ == 99n : Nat}
  e

law go_remainder:
  for +n: Nat
  for +m: Nat
  for +d: Nat
  for +r: Nat
  for +e: {Nat.add(m, r) == 99n : Nat}
  {Nat.is_lt(go_r(n, m, d, r), 100n) == True{} : Bool}

def go_remainder(n, m, d, r, e):
  match n m:
    case 0n _:
      %e : {Nat.is_lt(r, 1n+_) == True{} : Bool}
      lt_add(r, m)
    case 1n+np 0n:
      go_remainder(np, r, 1n+d, 0n, wrap_inv(r, e))
    case 1n+np 1n+mp:
      go_remainder(np, mp, d, 1n+r, step_inv(mp, r, e))

law go_exact:
  for +n: Nat
  for +m: Nat
  for +d: Nat
  for +r: Nat
  for +e: {Nat.add(m, r) == 99n : Nat}
  {Nat.add(r, Nat.add(Nat.mul(d, 100n), n)) == Nat.add(go_r(n, m, d, r), Nat.mul(go_q(n, m, d, r), 100n)) : Nat}

def go_exact(n, m, d, r, e):
  match n m:
    case 0n _:
      %Equal.sym(Nat, Nat.add(Nat.mul(d, 100n), 0n), Nat.mul(d, 100n), add_zero(Nat.mul(d, 100n))) : {Nat.add(r, _) == Nat.add(r, Nat.mul(d, 100n)) : Nat}
      {==}
    case 1n+np 0n:
      %Equal.sym(Nat, Nat.add(Nat.mul(d, 100n), 1n+np), 1n+Nat.add(Nat.mul(d, 100n), np), add_succ(Nat.mul(d, 100n), np)) : {Nat.add(r, _) == Nat.add(go_r(np, r, 1n+d, 0n), Nat.mul(go_q(np, r, 1n+d, 0n), 100n)) : Nat}
      %go_exact(np, r, 1n+d, 0n, wrap_inv(r, e)) : {Nat.add(r, 1n+Nat.add(Nat.mul(d, 100n), np)) == _ : Nat}
      %Equal.sym(Nat, r, 99n, e) : {Nat.add(_, 1n+Nat.add(Nat.mul(d, 100n), np)) == 100n+Nat.add(Nat.mul(d, 100n), np) : Nat}
      {==}
    case 1n+np 1n+mp:
      %Equal.sym(Nat, Nat.add(Nat.mul(d, 100n), 1n+np), 1n+Nat.add(Nat.mul(d, 100n), np), add_succ(Nat.mul(d, 100n), np)) : {Nat.add(r, _) == Nat.add(go_r(np, mp, d, 1n+r), Nat.mul(go_q(np, mp, d, 1n+r), 100n)) : Nat}
      %Equal.sym(Nat, Nat.add(r, 1n+Nat.add(Nat.mul(d, 100n), np)), 1n+Nat.add(r, Nat.add(Nat.mul(d, 100n), np)), add_succ(r, Nat.add(Nat.mul(d, 100n), np))) : {_ == Nat.add(go_r(np, mp, d, 1n+r), Nat.mul(go_q(np, mp, d, 1n+r), 100n)) : Nat}
      go_exact(np, mp, d, 1n+r, step_inv(mp, r, e))

law zero_le:
  for n: Nat
  {Nat.is_le(0n, n) == True{} : Bool}

def zero_le(n):
  match n:
    case 0n:
      {==}
    case 1n+p:
      {==}

law le_trans:
  for a: Nat
  for b: Nat
  for c: Nat
  for ab: {Nat.is_le(a, b) == True{} : Bool}
  for bc: {Nat.is_le(b, c) == True{} : Bool}
  {Nat.is_le(a, c) == True{} : Bool}

def le_trans(a, b, c, ab, bc):
  match a b c:
    case 0n _ 0n:
      {==}
    case 0n _ 1n+cp:
      {==}
    case 1n+ap 0n _:
      Empty.absurd({Nat.is_le(1n+ap, c) == True{} : Bool}, false_not_true(ab))
    case 1n+ap 1n+bp 0n:
      Empty.absurd({Nat.is_le(1n+ap, 0n) == True{} : Bool}, false_not_true(bc))
    case 1n+ap 1n+bp 1n+cp:
      le_trans(ap, bp, cp, ab, bc)

law le_add_left:
  for r: Nat
  for +x: Nat
  {Nat.is_le(x, Nat.add(r, x)) == True{} : Bool}

def le_add_left(r, x):
  match r:
    case 0n:
      le_refl(x)
    case 1n+ +p:
      le_step(x, Nat.add(p, x), le_add_left(p, x))

law le_add:
  for +c: Nat
  for +d: Nat
  for +x: Nat
  for +y: Nat
  for dc: {Nat.is_le(d, c) == True{} : Bool}
  for xy: {Nat.is_le(x, y) == True{} : Bool}
  {Nat.is_le(Nat.add(d, x), Nat.add(c, y)) == True{} : Bool}

def le_add(c, d, x, y, dc, xy):
  match c d:
    case 0n 0n:
      xy
    case 0n 1n+dp:
      Empty.absurd({Nat.is_le(Nat.add(1n+dp, x), y) == True{} : Bool}, false_not_true(dc))
    case 1n+cp 0n:
      le_step(x, Nat.add(cp, y), le_add(cp, 0n, x, y, zero_le(cp), xy))
    case 1n+cp 1n+dp:
      le_add(cp, dp, x, y, dc, xy)

law mul_le:
  for +p: Nat
  for +a: Nat
  for +b: Nat
  for +ab: {Nat.is_le(a, b) == True{} : Bool}
  {Nat.is_le(Nat.mul(p, a), Nat.mul(p, b)) == True{} : Bool}

def mul_le(p, a, b, ab):
  match p:
    case 0n:
      {==}
    case 1n+q:
      le_add(b, a, Nat.mul(q, a), Nat.mul(q, b), ab, mul_le(q, a, b, ab))

law mul_le_cancel:
  for a: Nat
  for b: Nat
  for e: {Nat.is_le(Nat.mul(a, 100n), Nat.mul(b, 100n)) == True{} : Bool}
  {Nat.is_le(a, b) == True{} : Bool}

def mul_le_cancel(a, b, e):
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+bp:
      {==}
    case 1n+ap 0n:
      Empty.absurd({Nat.is_le(1n+ap, 0n) == True{} : Bool}, false_not_true(e))
    case 1n+ap 1n+bp:
      mul_le_cancel(ap, bp, e)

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

law amount_fits:
  for +price: Nat
  for +discount: Nat
  {Nat.is_le(Nat.mul(Discount.discount_amount(price, discount), 100n), Nat.mul(price, discount)) == True{} : Bool}

def amount_fits(price, discount):
  %Equal.sym(Nat, Nat.mul(price, discount), Nat.add(go_r(Nat.mul(price, discount), 99n, 0n, 0n), Nat.mul(Discount.discount_amount(price, discount), 100n)), go_exact(Nat.mul(price, discount), 99n, 0n, 0n, {==})) : {Nat.is_le(Nat.mul(Discount.discount_amount(price, discount), 100n), _) == True{} : Bool}
  le_add_left(go_r(Nat.mul(price, discount), 99n, 0n, 0n), Nat.mul(Discount.discount_amount(price, discount), 100n))

law amount_le_price:
  for +price: Nat
  for +discount: Nat
  for valid: {Nat.is_le(discount, 100n) == True{} : Bool}
  {Nat.is_le(Discount.discount_amount(price, discount), price) == True{} : Bool}

def amount_le_price(price, discount, valid):
  +product = Nat.mul(price, discount)
  +amount = Discount.discount_amount(price, discount)
  mul_le_cancel(amount, price, le_trans(Nat.mul(amount, 100n), product, Nat.mul(price, 100n), amount_fits(price, discount), mul_le(price, discount, 100n, valid)))

law not_lt_zero:
  for n: Nat
  for e: {Nat.is_lt(n, 0n) == True{} : Bool}
  Empty

def not_lt_zero(n, e):
  match n:
    case 0n:
      false_not_true(e)
    case 1n+p:
      false_not_true(e)

law le_lt_trans:
  for +a: Nat
  for +b: Nat
  for +c: Nat
  for ab: {Nat.is_le(a, b) == True{} : Bool}
  for bc: {Nat.is_lt(b, c) == True{} : Bool}
  {Nat.is_lt(a, c) == True{} : Bool}

def le_lt_trans(a, b, c, ab, bc):
  match a b c:
    case 0n _ 0n:
      Empty.absurd({Nat.is_lt(0n, 0n) == True{} : Bool}, not_lt_zero(b, bc))
    case 0n _ 1n+cp:
      {==}
    case 1n+ap 0n _:
      Empty.absurd({Nat.is_lt(1n+ap, c) == True{} : Bool}, false_not_true(ab))
    case 1n+ap 1n+bp 0n:
      Empty.absurd({Nat.is_lt(1n+ap, 0n) == True{} : Bool}, false_not_true(bc))
    case 1n+ap 1n+bp 1n+cp:
      le_lt_trans(ap, bp, cp, ab, bc)

law lt_add_right:
  for +r: Nat
  for +k: Nat
  for +x: Nat
  for rk: {Nat.is_lt(r, k) == True{} : Bool}
  {Nat.is_lt(Nat.add(r, x), Nat.add(k, x)) == True{} : Bool}

def lt_add_right(r, k, x, rk):
  match r k:
    case 0n 0n:
      Empty.absurd({Nat.is_lt(x, x) == True{} : Bool}, false_not_true(rk))
    case 0n 1n+kp:
      lt_add(x, kp)
    case 1n+rp 0n:
      Empty.absurd({Nat.is_lt(Nat.add(1n+rp, x), x) == True{} : Bool}, false_not_true(rk))
    case 1n+rp 1n+kp:
      lt_add_right(rp, kp, x, rk)

law mul_lt_cancel:
  for +a: Nat
  for +b: Nat
  for e: {Nat.is_lt(Nat.mul(a, 100n), Nat.mul(1n+b, 100n)) == True{} : Bool}
  {Nat.is_le(a, b) == True{} : Bool}

def mul_lt_cancel(a, b, e):
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+bp:
      {==}
    case 1n+ap 0n:
      Empty.absurd({Nat.is_le(1n+ap, 0n) == True{} : Bool}, not_lt_zero(Nat.mul(ap, 100n), e))
    case 1n+ap 1n+bp:
      mul_lt_cancel(ap, bp, e)

def quot(n: Nat) -> Nat:
  Nat.div(n, 100n)

def rem(n: Nat) -> Nat:
  go_r(n, 99n, 0n, 0n)

law quot_fits:
  for +n: Nat
  {Nat.is_le(Nat.mul(quot(n), 100n), n) == True{} : Bool}

def quot_fits(n):
  %Equal.sym(Nat, n, Nat.add(rem(n), Nat.mul(quot(n), 100n)), go_exact(n, 99n, 0n, 0n, {==})) : {Nat.is_le(Nat.mul(quot(n), 100n), _) == True{} : Bool}
  le_add_left(rem(n), Nat.mul(quot(n), 100n))

law next_quot_is_too_big:
  for +n: Nat
  {Nat.is_lt(n, Nat.mul(1n+quot(n), 100n)) == True{} : Bool}

def next_quot_is_too_big(n):
  %Equal.sym(Nat, n, Nat.add(rem(n), Nat.mul(quot(n), 100n)), go_exact(n, 99n, 0n, 0n, {==})) : {Nat.is_lt(_, Nat.mul(1n+quot(n), 100n)) == True{} : Bool}
  lt_add_right(rem(n), 100n, Nat.mul(quot(n), 100n), go_remainder(n, 99n, 0n, 0n, {==}))

# a / 100 * 100 <= a <= b < (b / 100 + 1) * 100, so a / 100 <= b / 100.
law div_le:
  for +a: Nat
  for +b: Nat
  for ab: {Nat.is_le(a, b) == True{} : Bool}
  {Nat.is_le(quot(a), quot(b)) == True{} : Bool}

def div_le(a, b, ab):
  mul_lt_cancel(quot(a), quot(b), le_lt_trans(Nat.mul(quot(a), 100n), b, Nat.mul(1n+quot(b), 100n), le_trans(Nat.mul(quot(a), 100n), a, b, quot_fits(a), ab), next_quot_is_too_big(b)))

law sub_le_sub:
  for +a: Nat
  for +x: Nat
  for +y: Nat
  for xy: {Nat.is_le(x, y) == True{} : Bool}
  {Nat.is_le(Nat.sub(a, y), Nat.sub(a, x)) == True{} : Bool}

def sub_le_sub(a, x, y, xy):
  match a x y:
    case 0n _ _:
      {==}
    case 1n+ap 0n 0n:
      le_refl(ap)
    case 1n+ap 0n 1n+yp:
      le_step(Nat.sub(ap, yp), ap, sub_le(ap, yp))
    case 1n+ap 1n+xp 0n:
      Empty.absurd({Nat.is_le(1n+ap, Nat.sub(ap, xp)) == True{} : Bool}, false_not_true(xy))
    case 1n+ap 1n+xp 1n+yp:
      sub_le_sub(ap, xp, yp, xy)

def Laws.accepts_valid(price, discount, valid):
  %Equal.sym(Bool, Nat.is_le(discount, 100n), True{}, valid) : {Discount.checked(_, price, discount) == Some{Discount.final_price(price, discount)} : Maybe<&2, Nat>}
  {==}

def Laws.rejects_invalid(price, extra):
  {==}

def Laws.zero_discount(price):
  %Equal.sym(Nat, Nat.mul(price, 0n), 0n, mul_zero(price)) : {Some{Nat.sub(price, Nat.div(_, 100n))} == Some{price} : Maybe<&2, Nat>}
  %Equal.sym(Nat, Nat.sub(price, 0n), price, sub_zero(price)) : {Some{_} == Some{price} : Maybe<&2, Nat>}
  {==}

def Laws.full_discount(price):
  %Equal.sym(Nat, Nat.div(Nat.mul(price, 100n), 100n), price, div_mul(price)) : {Some{Nat.sub(price, _)} == Some{0n} : Maybe<&2, Nat>}
  %Equal.sym(Nat, Nat.sub(price, price), 0n, sub_self(price)) : {Some{_} == Some{0n} : Maybe<&2, Nat>}
  {==}

def Laws.never_exceeds_price(price, discount):
  sub_le(price, Nat.div(Nat.mul(price, discount), 100n))

def Laws.rounds_down(price, discount):
  +product = Nat.mul(price, discount)
  (go_r(product, 99n, 0n, 0n), (go_exact(product, 99n, 0n, 0n, {==}), go_remainder(product, 99n, 0n, 0n, {==})))

def Laws.conserves_price(price, discount, valid):
  sub_add(price, Discount.discount_amount(price, discount), amount_le_price(price, discount, valid))

def Laws.bigger_discount_never_costs_more(price, small, big, ordered):
  sub_le_sub(price, Discount.discount_amount(price, small), Discount.discount_amount(price, big), div_le(Nat.mul(price, small), Nat.mul(price, big), mul_le(price, small, big, ordered)))

def Laws.twenty_percent_of_100():
  {==}
