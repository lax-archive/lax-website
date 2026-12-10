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

/-- Uniform deletion among the $\mu+1$ entries of minimal `fitness`, including the offspring.
The minimum exists because the enlarged population is finite and nonempty. -/
def deletionIndex {n : ℕ} (fitness : BitString n → ℝ) {μ : ℕ+}
    (Q : Fin ((μ : ℕ) + 1) → BitString n) : PMF (Fin ((μ : ℕ) + 1)) :=
  PMF.uniformOfFinset
    (Finset.univ.filter fun i ↦ ∀ j, fitness (Q i) ≤ fitness (Q j))
    -- Lean checks this proof that a minimal entry exists; readers can skip it.
    (by simpa [Finset.filter_nonempty_iff] using Finite.exists_min fun j ↦ fitness (Q j))

end

end Lax343628.Algorithm
end
