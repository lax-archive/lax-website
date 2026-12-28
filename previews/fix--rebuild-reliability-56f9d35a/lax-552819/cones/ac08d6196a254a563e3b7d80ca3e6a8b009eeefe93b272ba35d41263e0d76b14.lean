-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.BinaryEntropy
import Mathlib.Tactic
import Mathlib.Topology.UnitInterval

-- Lax552819.ColumnMasks
section
namespace Lax552819.ColumnMasks

open scoped Classical

variable {p : ℕ}

abbrev Vector (p : ℕ) := Fin p → Bool

def zero (p : ℕ) : Vector p := fun _ => false

structure Law (p : ℕ) where
  mass : Vector p → ℝ
  pos : ∀ x, 0 < mass x
  total : ∑ x, mass x = 1

def Light (P : Law p) (θ : ℝ) : Prop := 1 - θ ≤ P.mass (zero p)

end Lax552819.ColumnMasks
end
