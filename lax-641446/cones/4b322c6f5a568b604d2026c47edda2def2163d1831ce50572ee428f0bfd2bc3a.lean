-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.LinearAlgebra.Charpoly.BaseChange
import Mathlib.RingTheory.AdjoinRoot
import Mathlib.RingTheory.Norm.Basic

-- Lax641446.TowerFiber
section
namespace Lax641446.TowerFiber

open Polynomial TensorProduct

open scoped TensorProduct

noncomputable section

def component {I : Type} (S : I → Type) [∀ i, CommRing (S i)] (p : Polynomial (∀ i, S i)) (i : I) :=
  p.map (Pi.evalRingHom S i)

axiom extend {R S T : Type} [CommRing R] [CommRing S] [CommRing T] [Algebra R S] [Algebra R T]
    {I : Type} [Finite I] (A : I → Type) [∀ i, CommRing (A i)] [∀ i, Algebra T (A i)]
    (base : T ⊗[R] S ≃ₐ[T] (∀ i, A i)) (p : Polynomial S) :
    let q := (p.map (Algebra.TensorProduct.includeRight (A:=T) (R:=R)).toRingHom).map base.toRingHom
    ∃ e : T ⊗[R] AdjoinRoot p ≃ₐ[T] (∀ i, AdjoinRoot (component A q i)),
      (∀ i, e (1 ⊗ₜ[R] AdjoinRoot.root p) i=AdjoinRoot.root (component A q i)) ∧
      ∀ (c : S) i, e (1 ⊗ₜ[R] AdjoinRoot.of p c) i=AdjoinRoot.of (component A q i) (base (1 ⊗ₜ[R] c) i)

end

end Lax641446.TowerFiber
end
