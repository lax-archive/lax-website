-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Polynomial.Roots
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.Tactic

-- Lax641446.FiniteWeights
section
namespace Lax641446.FiniteWeights
end Lax641446.FiniteWeights
end

-- Lax641446.EvaluationPencil
section
namespace Lax641446.EvaluationPencil

open Lax641446.FiniteWeights

open scoped BigOperators Classical

noncomputable section

variable {K : Type} [Field K] {m : ℕ}

axiom normalize (L : Submodule K (Fin m → K)) (d : ℕ) (room : d ≤ Module.finrank K L) :
    ∃ (f : Fin d → L) (atPoint : Fin d → Fin m), ∀ i k, (f i:Fin m → K) (atPoint k) = if i=k then 1 else 0

end

end Lax641446.EvaluationPencil
end
