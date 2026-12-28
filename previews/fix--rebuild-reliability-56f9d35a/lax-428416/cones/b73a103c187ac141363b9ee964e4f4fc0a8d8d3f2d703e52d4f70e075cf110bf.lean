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

structure CoordinateUnionNDR {ι E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (rows : Finset (Finset ι)) where
  height : C(ι → E,I)
  motion : C(I × (ι → E),ι → E)
  zero : ∀ x, height x = 0 ↔ x ∈ coordinateUnion rows
  start : ∀ x, motion (0,x) = x
  fixes : ∀ t, ∀ x ∈ coordinateUnion rows, motion (t,x) = x
  near : ∀ x, height x < 1 → motion (1,x) ∈ coordinateUnion rows
  scales : ∀ t x, ∃ c : ι → I,
    (∀ i, (∀ s ∈ rows, i ∉ s) → c i = 1) ∧ ∀ i, motion (t,x) i = (c i : ℝ) • x i

axiom coordinate_union_ndr {ι E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (rows : Finset (Finset ι)) : Nonempty (CoordinateUnionNDR (E := E) rows)

end Lax428416.ModificationDescent
end
