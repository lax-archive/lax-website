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

/-- The homotopy extension property for the inclusion of the subspace. -/
structure RelativeExtension {X : Type} [TopologicalSpace X] (S : Set X) : Prop where
  extend : ∀ (T : Type) [TopologicalSpace T] (f : C(X,T)) (h : C(I × S,T)),
    (∀ a : S, h (0,a) = f a.val) → ∃ k : C(I × X,T),
      (∀ x, k (0,x) = f x) ∧ ∀ t (a : S), k (t,a.val) = h (t,a)

axiom relative_extension_of_modification {Y X : Type} [TopologicalSpace Y] [TopologicalSpace X]
    (p : Y → X) (proper : IsProperMap p) (surj : Function.Surjective p) (Z K : Set X)
    (closedZ : IsClosed Z) (closedK : IsClosed K)
    (outside : ∀ y y', p y ∉ Z → p y = p y' → y = y')
    (extCenter : RelativeExtension {z : Z | z.val ∈ K})
    (extUnion : RelativeExtension (p ⁻¹' (K ∪ Z))) : RelativeExtension K

end Lax428416.ModificationDescent
end
