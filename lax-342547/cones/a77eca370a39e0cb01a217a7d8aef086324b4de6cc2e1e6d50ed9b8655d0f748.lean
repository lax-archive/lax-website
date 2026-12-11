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

-- Lax342547.GreedySpans
section
namespace Lax342547.GreedySpans

open scoped BigOperators

noncomputable def gain {K V : Type} [Field K] [AddCommGroup V] [Module K V]
    [FiniteDimensional K V] (W S : Submodule K V) : ℝ :=
  (Module.finrank K (W ⊔ S : Submodule K V) : ℝ)-Module.finrank K W

def Greedy {K V ι : Type} [Field K] [AddCommGroup V] [Module K V]
    [FiniteDimensional K V] (S : ι → Submodule K V) : Submodule K V → List ι → Prop
  | _, [] => True
  | W, i::l => (∀ j ∈ l, gain W (S j) ≤ gain W (S i)) ∧ Greedy S (W ⊔ S i) l

noncomputable def spanAfter {K V ι : Type} [Field K] [AddCommGroup V] [Module K V]
    (S : ι → Submodule K V) : Submodule K V → List ι → Submodule K V
  | W, [] => W
  | W, i::l => spanAfter S (W ⊔ S i) l

end Lax342547.GreedySpans
end

-- Lax342547.GreedyTails
section
namespace Lax342547.GreedyTails
end Lax342547.GreedyTails
end

-- Lax342547.CombinedSpans
section
namespace Lax342547.CombinedSpans

open Lax342547.GreedySpans Lax342547.GreedyTails

open scoped BigOperators

axiom span_after_product {K V W ι : Type} [Field K] [AddCommGroup V] [Module K V]
    [AddCommGroup W] [Module K W]
    (C : ι → Submodule K V) (R : ι → Submodule K W)
    (U : Submodule K V) (Z : Submodule K W) (l : List ι) :
    spanAfter (fun i => (C i).prod (R i)) (U.prod Z) l =
      (spanAfter C U l).prod (spanAfter R Z l)

end Lax342547.CombinedSpans
end
