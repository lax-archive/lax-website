-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Field
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.BigOperators.Group.List
import Mathlib.Data.Finset.Max
import Mathlib.Data.List.Sort
import Mathlib.Data.Real.Basic
import Mathlib.LinearAlgebra.BilinearForm.Properties
import Mathlib.LinearAlgebra.Dual.Lemmas
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.LinearAlgebra.Matrix.Rank
import Mathlib.LinearAlgebra.Pi
import Mathlib.Tactic

-- Lax342547.CoverClasses
section
namespace Lax342547.CoverClasses
end Lax342547.CoverClasses
end

-- Lax342547.ComponentSpaces
section
namespace Lax342547.ComponentSpaces

open Lax342547.CoverClasses

open scoped BigOperators

noncomputable def coordinateSpace {K e : Type} [Field K] {V : e → Type}
    [∀ i, AddCommGroup (V i)] [∀ i, Module K (V i)] (S : ∀ i, Submodule K (V i)) :
    Submodule K (∀ i, V i) where
  carrier := {v | ∀ i, v i ∈ S i}
  zero_mem' := fun i => (S i).zero_mem
  add_mem' := fun h g i => (S i).add_mem (h i) (g i)
  smul_mem' := fun c _ h i => (S i).smul_mem c (h i)

end Lax342547.ComponentSpaces
end

-- Lax342547.ComponentDuals
section
namespace Lax342547.ComponentDuals

open Lax342547.ComponentSpaces Lax342547.CoverClasses

open scoped BigOperators

axiom diagonal_dual_range {K e : Type} [Field K] [Fintype e] [DecidableEq e]
    {V W : e → Type} [∀ i, AddCommGroup (V i)] [∀ i, Module K (V i)]
    [∀ i, AddCommGroup (W i)] [∀ i, Module K (W i)] (M : ∀ i, V i →ₗ[K] W i) :
    (LinearMap.range (LinearMap.piMap M).dualMap).map (LinearMap.lsum K V K).symm.toLinearMap =
      coordinateSpace (fun i => LinearMap.range (M i).dualMap)

end Lax342547.ComponentDuals
end
