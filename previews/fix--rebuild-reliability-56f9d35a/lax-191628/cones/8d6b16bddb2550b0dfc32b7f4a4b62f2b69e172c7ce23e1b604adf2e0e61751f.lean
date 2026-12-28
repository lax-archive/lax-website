-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.Log.Basic

-- Lax191628.Geometry
section
namespace Lax191628.Geometry

variable {V D : Type} [LinearOrder D] {n : ℕ}

def Isolated (π : Equiv.Perm (Fin n)) (p q : Fin n) : Prop :=
  p ≠ q ∧ ∃ a b c d : ℝ, ∀ i : Fin n,
    ((i.val : ℝ) ∈ Set.Icc a b ∧ ((π i).val : ℝ) ∈ Set.Icc c d) ↔ i = p ∨ i = q

def Proper {r : ℕ} (π : Equiv.Perm (Fin n)) (f : Fin n → Fin r) : Prop :=
  ∀ p q, Isolated π p q → f p ≠ f q

end Lax191628.Geometry
end
