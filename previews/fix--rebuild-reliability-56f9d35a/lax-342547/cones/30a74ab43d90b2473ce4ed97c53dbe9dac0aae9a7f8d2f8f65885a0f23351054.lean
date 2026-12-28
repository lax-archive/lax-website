-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finset.Max
import Mathlib.Data.Real.Basic
import Mathlib.LinearAlgebra.Basis.VectorSpace
import Mathlib.LinearAlgebra.BilinearForm.Properties
import Mathlib.LinearAlgebra.Dual.Lemmas
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.LinearAlgebra.Matrix.Rank
import Mathlib.LinearAlgebra.Pi

-- Lax342547.QuotientFactorLifts
section
namespace Lax342547.QuotientFactorLifts

axiom column_difference_in_cover {K U W : Type} [Field K]
    [AddCommGroup U] [Module K U] [AddCommGroup W] [Module K W]
    (S : Submodule K W) (C : U →ₗ[K] (W ⧸ S)) (P₁ P₂ : U →ₗ[K] W)
    (h₁ : S.mkQ.comp P₁ = C) (h₂ : S.mkQ.comp P₂ = C) :
    LinearMap.range (P₁-P₂) ≤ S

end Lax342547.QuotientFactorLifts
end
