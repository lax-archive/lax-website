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
