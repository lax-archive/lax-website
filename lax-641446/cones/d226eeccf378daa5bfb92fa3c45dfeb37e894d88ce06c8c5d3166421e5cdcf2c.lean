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

axiom scalar_extension {A T H : Type} [CommRing A] [CommRing T] [Algebra R A] [Algebra R T]
    [Fintype H] [DecidableEq H] (b : Basis H R A) :
    Algebra.discr T (b.baseChange T) = algebraMap R T (Algebra.discr R b)

end

end Lax641446.TowerProduct
end
