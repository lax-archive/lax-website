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

/-- A population of positive size $\mu$, listed as $\mu$ individuals with indices, so that equal
individuals count separately. An iteration writes the offspring into the slot of the deleted
individual, or leaves the population unchanged if the offspring itself is deleted or discarded;
up to the order of the individuals, this is adding it and then deleting. -/
abbrev Population (n : ℕ) (μ : ℕ+) := Fin μ → BitString n

end

end Lax637351.Algorithm
end
