-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Data.Finset.Max
import Mathlib.Data.Fintype.Powerset
import Mathlib.Tactic.Positivity

-- Lax641446.FiniteCuts
section
namespace Lax641446.FiniteCuts

/-- A nonempty proper subset of the vertices. -/
def IsCut {n : ℕ} (S : Finset (Fin n)) : Prop := 0 < S.card ∧ S.card < n

instance {n : ℕ} (S : Finset (Fin n)) : Decidable (IsCut S) :=
  inferInstanceAs (Decidable (0 < S.card ∧ S.card < n))

def cuts (n : ℕ) : Finset (Finset (Fin n)) := Finset.univ.filter IsCut

@[simp] theorem mem_cuts {n : ℕ} {S : Finset (Fin n)} : S ∈ cuts n ↔ IsCut S := by
  simp [cuts]

end Lax641446.FiniteCuts
end
