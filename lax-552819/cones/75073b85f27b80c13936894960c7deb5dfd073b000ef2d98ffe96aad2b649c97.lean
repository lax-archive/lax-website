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

structure Law (p : ℕ) where
  mass : Vector p → ℝ
  pos : ∀ x, 0 < mass x
  total : ∑ x, mass x = 1

def Mix (P Q : Law p) (t : unitInterval) (R : Law p) : Prop :=
  ∀ x, R.mass x = (1-(t:ℝ))*P.mass x + (t:ℝ)*Q.mass x

end Lax552819.ColumnMasks
end
