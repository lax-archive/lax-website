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

/-- In a neighborhood of the point, the endpoint of a local homotopy
lies in the subset. The homotopy fixes the subset wherever defined. -/
def LocalDeformationAt {X : Type*} [TopologicalSpace X] (S : Set X) (x : X) : Prop :=
  ∃ U V : Set X, IsOpen U ∧ IsOpen V ∧ x ∈ V ∧ V ⊆ U ∧
    ∃ H : C(I × U,X), (∀ y : U, H (0,y) = y.val) ∧
      (∀ t (y : U), y.val ∈ S → H (t,y) = y.val) ∧
      ∀ y : U, y.val ∈ V → H (1,y) ∈ S

axiom compact_extension_of_local_deformations {X : Type} [TopologicalSpace X]
    [TopologicalSpace.MetrizableSpace X] (S : Set X) (compact : IsCompact S)
    (charts : ∀ x ∈ S, LocalDeformationAt S x) : RelativeExtension S

end Lax428416.ModificationDescent
end
