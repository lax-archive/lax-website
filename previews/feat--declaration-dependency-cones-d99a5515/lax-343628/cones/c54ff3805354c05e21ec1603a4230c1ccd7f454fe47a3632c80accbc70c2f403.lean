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

/-- The number of one-bits in a string. -/
def ones {n : ℕ} (x : BitString n) : ℕ :=
  ∑ j : Fin n, (x j : ℕ)

/-- The function $\mathrm{Jump}_k$ with jump size `k`, usually considered for $n\ge2$ and
$1\le k\le n/2$. Fitness values are real numbers; natural-number subtraction is truncated
at zero. -/
def jump {n : ℕ} (k : ℕ) (x : BitString n) : ℝ :=
  if ones x ≤ n - k ∨ ones x = n then (k + ones x : ℕ) else (n - ones x : ℕ)

end

end Lax343628.Algorithm
end
