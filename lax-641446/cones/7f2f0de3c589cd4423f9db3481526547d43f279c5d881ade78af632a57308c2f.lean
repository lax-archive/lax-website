-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.LinearAlgebra.Matrix.Block
import Mathlib.LinearAlgebra.TensorProduct.Basis
import Mathlib.RingTheory.Discriminant
import Mathlib.RingTheory.Norm.Basic

-- Lax641446.TowerProduct
section
namespace Lax641446.TowerProduct

open Module

open scoped BigOperators TensorProduct Classical

noncomputable section

variable {R I : Type} [CommRing R] [Fintype I] [orderI : LinearOrder I] {S : I → Type}
    [∀ i, CommRing (S i)] [∀ i, Algebra R (S i)] {J : I → Type} [fiberFinite : ∀ i, Fintype (J i)]

axiom operations {R I : Type} [CommRing R] [Fintype I] [LinearOrder I] {S : I → Type}
    [∀ i, CommRing (S i)] [∀ i, Algebra R (S i)] {J : I → Type} [∀ i, Fintype (J i)]
    (b : ∀ i, Basis (J i) R (S i)) (x : ∀ i, S i) :
    Algebra.trace R (∀ i, S i) x = ∑ i, Algebra.trace R (S i) (x i) ∧
    Algebra.norm R x = ∏ i, Algebra.norm R (x i)

end

end Lax641446.TowerProduct
end
