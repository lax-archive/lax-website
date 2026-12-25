-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.Pi
import Mathlib.Order.WellFounded
import Mathlib.Order.WellQuasiOrder

-- Lax435692.Search
section
namespace Lax435692.Search

abbrev Word (n : ℕ) := Fin n → ℕ

variable {n : ℕ}

def extendible (φ : ℕ → ℕ) : ℕ → ℕ → List (Word n) → Bool
  | 0, _, _ => true
  | l + 1, t, xs =>
    decide (∃ v : Fin n → Fin (φ t + 1),
      (∀ w ∈ xs, ¬ ∀ i, w i ≤ (v i).val) ∧
        extendible φ l (t + 1) ((fun i => (v i).val) :: xs) = true)

def exhausted (n : ℕ) (φ : ℕ → ℕ) (l : ℕ) : Prop :=
  extendible (n := n) φ l 1 [] = false

axiom terminates (n : ℕ) (φ : ℕ → ℕ) : ∃ l, exhausted n φ l

end Lax435692.Search
end
