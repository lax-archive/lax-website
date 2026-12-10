-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Real.Basic

-- Lax793645.FiniteProbability
section
namespace Lax793645.FiniteProbability

noncomputable section

open scoped BigOperators

abbrev Weight (A : Type*) := A → ℝ

def l1 {A : Type*} [Fintype A] (x y : Weight A) : ℝ := ∑ a, |x a - y a|

def HasNet {A : Type*} [Fintype A] (P : Weight A → Prop) (r : ℕ) (ε : ℝ) : Prop :=
  ∃ t : ℕ, t ≤ r ∧ ∃ f : Fin t → Weight A, ∀ x, P x → ∃ i, l1 x (f i) ≤ ε

end

end Lax793645.FiniteProbability
end
