-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Polynomial.Roots
import Mathlib.Algebra.Polynomial.Splits
import Mathlib.FieldTheory.Finite.Basic
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.Tactic

-- Lax641446.TowerDescent
section
namespace Lax641446.TowerDescent

noncomputable section

variable {F K : Type} [Field F] [Field K] [Algebra F K]

axiom fixed_scalar [Fintype F] {x : K} (fix : x^(Fintype.card F)=x) : ∃ a : F, algebraMap F K a=x

end

end Lax641446.TowerDescent
end
