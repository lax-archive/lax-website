-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.LinearAlgebra.TensorProduct.Basis
import Mathlib.RingTheory.TensorProduct.Basic

-- Lax641446.TowerEvaluations
section
namespace Lax641446.TowerEvaluations

open Module

open scoped TensorProduct

noncomputable section

axiom split {R T A I J : Type} [Field R] [Field T] [CommRing A] [Algebra R A] [Algebra R T]
    [Fintype I] [Fintype J] (b : Basis I R A) (φ : J → A →ₐ[R] T)
    (apart : Function.Injective φ) (size : Fintype.card I=Fintype.card J) :
    ∃ e : T ⊗[R] A ≃ₐ[T] (J → T), ∀ a i, e (1 ⊗ₜ[R] a) i = φ i a

end

end Lax641446.TowerEvaluations
end
