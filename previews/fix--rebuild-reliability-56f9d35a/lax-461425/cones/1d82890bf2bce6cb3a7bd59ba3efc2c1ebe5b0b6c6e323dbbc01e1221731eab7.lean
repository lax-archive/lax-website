-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.GroupTheory.GroupAction.FixingSubgroup
import Mathlib.GroupTheory.Index
import Mathlib.GroupTheory.SpecificGroups.Alternating

-- Lax461425.DixonMortimer
section
namespace Lax461425.DixonMortimer

open Equiv

/-- A subgroup of `Sym n` of small index contains the pointwise stabiliser, in the
alternating group, of fewer than `r` points. -/
axiom exists_fixingSubgroup_inf_alternatingGroup_le {n r : ℕ} (hn : 20 ≤ n) (hr : 1 ≤ r)
    (hrn : 2 * r ≤ n) (H : Subgroup (Perm (Fin n)))
    (hhalf : 2 * H.index < n.choose (n / 2)) (hr' : H.index < n.choose r) :
    ∃ T : Set (Fin n), T.ncard < r ∧
      fixingSubgroup (Perm (Fin n)) T ⊓ alternatingGroup (Fin n) ≤ H

end Lax461425.DixonMortimer
end
