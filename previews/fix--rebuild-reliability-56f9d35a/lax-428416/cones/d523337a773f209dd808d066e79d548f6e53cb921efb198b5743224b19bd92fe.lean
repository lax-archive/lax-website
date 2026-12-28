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

/-- A row specifies the coordinates required to vanish on one subspace. -/
def coordinateUnion {ι E : Type*} [Zero E] (rows : Finset (Finset ι)) : Set (ι → E) :=
  {x | ∃ row ∈ rows, ∀ i ∈ row, x i = 0}

/-- In a neighborhood of the point, the endpoint of a local homotopy
lies in the subset. The homotopy fixes the subset wherever defined. -/
def LocalDeformationAt {X : Type*} [TopologicalSpace X] (S : Set X) (x : X) : Prop :=
  ∃ U V : Set X, IsOpen U ∧ IsOpen V ∧ x ∈ V ∧ V ⊆ U ∧
    ∃ H : C(I × U,X), (∀ y : U, H (0,y) = y.val) ∧
      (∀ t (y : U), y.val ∈ S → H (t,y) = y.val) ∧
      ∀ y : U, y.val ∈ V → H (1,y) ∈ S

axiom local_deformation_of_coordinate_chart {X ι E : Type*} [TopologicalSpace X]
    [NormedAddCommGroup E] [NormedSpace ℝ E] (S U : Set X) (openU : IsOpen U)
    (a : U) (inTarget : a.val ∈ S) (rows : Finset (Finset ι)) (A : Set (ι → E))
    (chart : U ≃ₜ A) (identifies : ∀ y : U, y.val ∈ S ↔ (chart y).val ∈ coordinateUnion rows)
    (stable : ∀ x ∈ A, ∀ c : ι → I, (∀ i, (∀ s ∈ rows, i ∉ s) → c i = 1) →
      (fun i => (c i : ℝ) • x i) ∈ A) : LocalDeformationAt S a.val

end Lax428416.ModificationDescent
end
