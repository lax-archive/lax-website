-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.Log.Basic

-- Lax191628.Geometry
section
namespace Lax191628.Geometry

variable {V D : Type} [LinearOrder D] {n : ℕ}

def Cover (x y : V → D) (p q : V) : Prop :=
  x p < x q ∧ y p < y q ∧
  ¬ ∃ r, x p < x r ∧ x r < x q ∧ y p < y r ∧ y r < y q

def Independent (x y : V → D) (s : Finset V) : Prop :=
  ∀ p ∈ s, ∀ q ∈ s, ¬ Cover x y p q

def Isolated (π : Equiv.Perm (Fin n)) (p q : Fin n) : Prop :=
  p ≠ q ∧ ∃ a b c d : ℝ, ∀ i : Fin n,
    ((i.val : ℝ) ∈ Set.Icc a b ∧ ((π i).val : ℝ) ∈ Set.Icc c d) ↔ i = p ∨ i = q

def Proper {r : ℕ} (π : Equiv.Perm (Fin n)) (f : Fin n → Fin r) : Prop :=
  ∀ p q, Isolated π p q → f p ≠ f q

end Lax191628.Geometry
end

-- Lax191628.LowerBound
section
namespace Lax191628.LowerBound

open Geometry Real

def Holds : Prop :=
  ∃ c : ℝ, 0 < c ∧ ∃ n₀ : ℕ, ∀ n : ℕ, n₀ ≤ n →
    ∃ π : Equiv.Perm (Fin n),
      (∀ s : Finset (Fin n), Independent id π s →
        (s.card : ℝ) ≤ n * exp (-(c * log n / log (log n)))) ∧
      (∀ (r : ℕ) (f : Fin n → Fin r), Proper π f →
        exp (c * log n / log (log n)) ≤ (r : ℝ))

axiom lowerBound : Holds

end Lax191628.LowerBound
end
