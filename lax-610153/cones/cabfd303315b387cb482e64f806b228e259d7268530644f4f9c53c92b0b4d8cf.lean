-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Nat.Basic

-- Lax610153.CappedWidth
section
namespace Lax610153.CappedWidth

/-- Multiply with both inputs and the result bounded by the cap. -/
def cappedMul (cap a b : ℕ) : ℕ :=
  min cap (min cap a * min cap b)

/-- Repeated squaring with saturation after every product. -/
def cappedPow (cap base exponent : ℕ) : ℕ :=
  if zero : exponent = 0 then min cap 1
  else
    let half := cappedPow cap base (exponent / 2)
    let square := cappedMul cap half half
    if exponent % 2 = 0 then square else cappedMul cap square base
termination_by exponent
decreasing_by exact Nat.div_lt_self (Nat.pos_of_ne_zero zero) (by decide)

/-- Evaluate the manuscript's width up to the cap `n+1`. In the first
power the exponent is exact. In the final power of two the saturated
exponent suffices. -/
def cappedWidth (n k : ℕ) : ℕ :=
  let cap := n+1
  let denominator := 64*k
  let m := 16*denominator
  let s := cappedMul cap 40 denominator
  let K := cappedPow cap (cappedMul cap 20 (cappedMul cap (cappedMul cap s s) s)) m
  let C := cappedPow cap (cappedMul cap (cappedMul cap m s) K) 128
  let a := cappedMul cap (cappedMul cap 8 (cappedMul cap C C)) denominator
  cappedPow cap 2 (cappedMul cap 130 a)

end Lax610153.CappedWidth
end
