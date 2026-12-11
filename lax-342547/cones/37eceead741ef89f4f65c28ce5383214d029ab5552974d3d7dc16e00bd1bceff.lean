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

-- Lax342547.FilterOccurrences
section
namespace Lax342547.FilterOccurrences

axiom filter_subtype_card {ι : Type} [DecidableEq ι] (I : Finset ι) (P : ι → Prop) : by
    classical
    exact (Finset.univ.filter (fun i : I => P i.val)).card = (I.filter P).card

end Lax342547.FilterOccurrences
end
