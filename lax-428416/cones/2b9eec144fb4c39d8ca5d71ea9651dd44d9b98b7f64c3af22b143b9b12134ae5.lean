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

/-- A row specifies the coordinates required to vanish on one subspace. -/
def coordinateUnion {ι E : Type*} [Zero E] (rows : Finset (Finset ι)) : Set (ι → E) :=
  {x | ∃ row ∈ rows, ∀ i ∈ row, x i = 0}

axiom coordinate_union_pair_extension {ι E : Type} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (ambient target : Finset (Finset ι)) :
    RelativeExtension {x : coordinateUnion (E := E) ambient | x.val ∈ coordinateUnion target}

end Lax428416.ModificationDescent
end
