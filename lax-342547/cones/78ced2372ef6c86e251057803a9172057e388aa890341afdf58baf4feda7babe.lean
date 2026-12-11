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

axiom lift_common_factor {K D U V W X : Type} [Field K]
    [AddCommGroup D] [Module K D] [AddCommGroup U] [Module K U]
    [AddCommGroup V] [Module K V] [AddCommGroup W] [Module K W]
    [AddCommGroup X] [Module K X]
    (π : W →ₗ[K] X) (C : U →ₗ[K] X) (M : V →ₗ[K] W)
    (B : D →ₗ[K] V) (R : D →ₗ[K] U)
    (hC : Function.Injective C) (hR : Function.Surjective R)
    (hπ : Disjoint (LinearMap.range M) (LinearMap.ker π))
    (hrange : LinearMap.range (M.comp B) = LinearMap.range M)
    (hcommon : π.comp (M.comp B) = C.comp R) :
    ∃ P : U →ₗ[K] W, ∃ Q : V →ₗ[K] U,
      P.comp Q = M ∧ π.comp P = C ∧ Q.comp B = R

end Lax342547.QuotientFactorLifts
end
