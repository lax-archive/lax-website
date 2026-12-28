-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finset.Max
import Mathlib.Data.Int.Interval
import Mathlib.Data.Real.Basic

-- Lax610153.Words
section
namespace Lax610153.Words

variable {α : Type*} (σ : ℤ → α)

def SameWord (r i j : ℤ) : Prop :=
  ∀ d ∈ Set.Icc (-r) r, σ (i + d) = σ (j + d)

/-- An endpoint of a window of distinct words attains its least priority. -/
def Marked (s : ℤ) (priority : ℤ → ℝ) (i : ℤ) : Prop :=
  ∃ a : ℤ, (i = a ∨ i = a + s) ∧
    (∀ x ∈ Set.Icc a (a + s), ∀ y ∈ Set.Icc a (a + s),
      x < y → ¬ SameWord σ (3*s) x y) ∧
    ∀ j ∈ Set.Icc a (a + s), priority i ≤ priority j

end Lax610153.Words
end
