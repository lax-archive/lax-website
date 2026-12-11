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
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.LinearAlgebra.Pi
import Mathlib.LinearAlgebra.Prod
import Mathlib.Tactic

-- Lax342547.CoverCounts
section
namespace Lax342547.CoverCounts

axiom covered_count_lower_bound {ι : Type} (I : Finset ι) (P : ι → Prop)
    (b t : ℕ) (rank d : ℝ) (hI : I.card = b) (hbt : 2*t ≤ b)
    (hr : rank < (t : ℝ)/4) (hd : d < (b : ℝ)/4)
    (hc : by classical exact ((I.filter P).card : ℝ) ≤ rank+d) : by
      classical
      exact t ≤ (I.filter (fun i => ¬ P i)).card

end Lax342547.CoverCounts
end
