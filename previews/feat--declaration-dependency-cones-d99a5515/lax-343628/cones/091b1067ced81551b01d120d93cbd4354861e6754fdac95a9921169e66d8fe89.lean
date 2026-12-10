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

/-- A population of positive size $\mu$, with entries indexed separately even when equal.
An iteration writes the offspring into the slot of the deleted entry, or discards it if it
is deleted itself; up to the order of entries, this is adding it and then deleting. -/
abbrev Population (n : ℕ) (μ : ℕ+) := Fin (μ : ℕ) → BitString n

end

end Lax343628.Algorithm
end
