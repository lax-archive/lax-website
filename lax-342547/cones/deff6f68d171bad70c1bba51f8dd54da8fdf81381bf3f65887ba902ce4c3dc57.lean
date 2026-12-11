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

axiom row_difference_in_cover {K U V : Type} [Field K]
    [AddCommGroup U] [Module K U] [AddCommGroup V] [Module K V]
    [FiniteDimensional K V]
    (T : Submodule K (Module.Dual K V)) (R : T.dualCoannihilator →ₗ[K] U)
    (Q₁ Q₂ : V →ₗ[K] U)
    (h₁ : Q₁.comp T.dualCoannihilator.subtype = R)
    (h₂ : Q₂.comp T.dualCoannihilator.subtype = R) :
    LinearMap.range (Q₁-Q₂).dualMap ≤ T

end Lax342547.QuotientFactorLifts
end
