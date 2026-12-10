-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.PNat.Basic
import Mathlib.Probability.Distributions.Uniform
import Mathlib.Probability.ProbabilityMassFunction.Constructions

-- Lax637351.Algorithm
section
namespace Lax637351.Algorithm.step
end Lax637351.Algorithm.step

namespace Lax637351.Algorithm

open scoped ENNReal Classical

noncomputable section

/-- A bit string in $\{0,1\}^n$. `Fin n` indexes positions $0,\ldots,n-1$;
`Fin 2` consists of the values zero and one. -/
abbrev BitString (n : ℕ) := Fin n → Fin 2

/-- The all-one string $1^n$, the unique optimum of $\mathrm{Jump}_k$ when $1\le k\le n$. -/
def optimum (n : ℕ) : BitString n := fun _ ↦ 1

/-- A coin flip, `true` with probability $p$ for $0\le p\le1$.
Outside this interval it always returns `false`; all algorithm claims use valid probabilities. -/
def coin (p : ℝ) : PMF Bool :=
  if h : 0 ≤ p ∧ p ≤ 1 then
    PMF.ofFintype (fun b : Bool ↦ ENNReal.ofReal (if b then p else 1 - p))
      -- Lean checks this proof that the probabilities sum to one; readers can skip it.
      (by simp_all [← ENNReal.ofReal_add])
  else PMF.pure false

/-- Independent random bits, each equal to one with probability $p$: a string $x$ has
probability $p^{|x|_1}(1-p)^{n-|x|_1}$ for $0\le p\le1$. Here `coin p (x j = 1)` is $p$ if
$x_j=1$ and $1-p$ if $x_j=0$. -/
def independentBits (n : ℕ) (p : ℝ) : PMF (BitString n) :=
  PMF.ofFintype (fun x ↦ ∏ j, coin p (x j = 1))
    -- Lean checks this proof that the probabilities sum to one; readers can skip it.
    (by
      have h := (coin p).tsum_coe
      rw [tsum_fintype] at h
      rw [← Fintype.prod_sum (fun (_ : Fin n) (b : Fin 2) ↦ coin p (b = 1))]
      simp [Fin.sum_univ_two, add_comm] at h ⊢
      simp [h])

end

end Lax637351.Algorithm
end
