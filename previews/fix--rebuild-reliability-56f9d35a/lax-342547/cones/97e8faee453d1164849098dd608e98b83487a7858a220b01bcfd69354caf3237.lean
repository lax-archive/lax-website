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
import Mathlib.Tactic

-- Lax342547.GreedySpans
section
namespace Lax342547.GreedySpans
end Lax342547.GreedySpans
end

-- Lax342547.GreedyTails
section
namespace Lax342547.GreedyTails
end Lax342547.GreedyTails
end

-- Lax342547.ActualDeficits
section
namespace Lax342547.ActualDeficits

open Lax342547.GreedySpans Lax342547.GreedyTails

open scoped BigOperators

noncomputable def projectedDeficit {K V ι : Type} [Field K] [DecidableEq ι]
    [AddCommGroup V] [Module K V] [FiniteDimensional K V]
    (S : ι → Submodule K V) (W : Submodule K V) (l : List ι) : ℝ :=
    (l.map (fun i => (Module.finrank K ((S i).map W.mkQ) : ℝ))).sum-
      Module.finrank K (l.toFinset.sup (fun i => (S i).map W.mkQ) : Submodule K (V ⧸ W))

end Lax342547.ActualDeficits
end
