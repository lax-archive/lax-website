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

end Lax191628.Geometry
end

-- Lax191628.Scale
section
namespace Lax191628.Scale

open Geometry

/-- Natural logarithm of the side length at k = 2^j. -/
noncomputable def logSide (j : ℕ) :=
  ((2:ℝ)^j + 512 * (2:ℝ)^j * j) * Real.log 2 + 2 * (2^j - (1:ℝ)) * Real.log 100

def Witness (j : ℕ) : Prop :=
  ∃ (V D : Type) (_ : Fintype V) (_ : LinearOrder D) (x y : V → D),
    Function.Injective x ∧ Function.Injective y ∧
    0 < Fintype.card V ∧
    (Fintype.card V : ℝ) ≤ Real.exp (logSide j) ∧
    ∀ s : Finset V, Independent x y s →
      (s.card : ℝ) ≤ Fintype.card V * Real.exp (-(178 / 1000) * (2 : ℝ)^j)

axiom construction : ∀ j : ℕ, Witness j

end Lax191628.Scale
end
