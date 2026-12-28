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

-- Lax342547.ModeBudgets
section
namespace Lax342547.ModeBudgets

open scoped BigOperators

axiom mode_span_budget {K V ι : Type} [Field K] [Fintype ι] [DecidableEq ι]
    [AddCommGroup V] [Module K V] [FiniteDimensional K V]
    (S : ι → Submodule K V) (r : ℝ) (hr : 0 ≤ r)
    (hS : ∀ i, (Module.finrank K (S i) : ℝ) ≤ r) (I : Finset ι) :
    (Module.finrank K (I.sup S : Submodule K V) : ℝ) ≤ r*Fintype.card ι

end Lax342547.ModeBudgets
end
