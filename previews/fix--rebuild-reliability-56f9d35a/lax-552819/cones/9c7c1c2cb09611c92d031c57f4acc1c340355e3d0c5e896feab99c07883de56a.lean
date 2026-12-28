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

abbrev Index (p : ℕ) := Fin p → Fin p

def toggle (f : Index p) (x y : Vector p) : Vector p := fun i => x (f i) ^^ y i

end Lax552819.ColumnMasks
end
