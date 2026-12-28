-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Normed.Module.Basic
import Mathlib.Topology.Homotopy.Equiv
import Mathlib.Topology.Maps.Proper.Basic
import Mathlib.Topology.Piecewise

-- Lax428416.ModificationDescent
section
namespace Lax428416.ModificationDescent

open Set ContinuousMap

open scoped unitInterval

structure DeformsOnto {X : Type*} [TopologicalSpace X] (S : Set X) where
  H : C(I × X, X)
  start : ∀ x, H (0, x) = x
  stop : ∀ x, H (1, x) ∈ S
  fixes : ∀ t, ∀ x ∈ S, H (t, x) = x

axiom descend_deformation {Y X : Type*} [TopologicalSpace Y] [TopologicalSpace X]
    (p : Y → X) (proper : IsProperMap p) (surj : Function.Surjective p) (Z K : Set X)
    (outside : ∀ y y', p y ∉ Z → p y = p y' → y = y')
    (D : DeformsOnto (p ⁻¹' (K ∪ Z))) : Nonempty (DeformsOnto (K ∪ Z))

end Lax428416.ModificationDescent
end
