-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.PNat.Basic
import Mathlib.Probability.Distributions.Uniform
import Mathlib.Probability.ProbabilityMassFunction.Constructions

-- Lax343628.Algorithm
section
namespace Lax343628.Algorithm.step
end Lax343628.Algorithm.step

namespace Lax343628.Algorithm

open scoped ENNReal Classical BigOperators

noncomputable section

/-- A string in $\{0,1\}^n$. `Fin n` indexes positions $0,\ldots,n-1$;
`Fin 2` consists of the values zero and one. -/
abbrev BitString (n : ℕ) := Fin n → Fin 2

/-- The all-one string $1^n$, the unique optimum of $\mathrm{Jump}_k$ when $1\le k\le n$. -/
def optimum (n : ℕ) : BitString n := fun _ ↦ 1

/-- A Bernoulli bit, equal to one with probability $p$ for $0\le p\le1$.
Outside this interval it always returns the bit 0; all algorithm claims use valid probabilities. -/
def coin (p : ℝ) : PMF (Fin 2) :=
  if h : 0 ≤ p ∧ p ≤ 1 then
    PMF.ofFintype (fun b : Fin 2 ↦ ENNReal.ofReal (if b = 1 then p else 1 - p))
      -- Lean checks this proof that the probabilities sum to one; readers can skip it.
      (by simp_all [Fin.sum_univ_two, ← ENNReal.ofReal_add])
  else PMF.pure 0

/-- Independent Bernoulli bits, each equal to one with probability $p$: a string $x$ has
probability $\prod_j \Pr[\text{coin}=x_j]$, which is $p^{|x|_1}(1-p)^{n-|x|_1}$ for
$0\le p\le1$. Here `coin p b` is the probability that the coin shows the bit `b`. -/
def independentBits (n : ℕ) (p : ℝ) : PMF (BitString n) :=
  PMF.ofFintype (fun x ↦ ∏ j, coin p (x j))
    -- Lean checks this proof that the probabilities sum to one; readers can skip it.
    (by
      have h := (coin p).tsum_coe
      rw [tsum_fintype] at h
      rw [← Fintype.prod_sum]
      simp [h])

end

end Lax343628.Algorithm
end
