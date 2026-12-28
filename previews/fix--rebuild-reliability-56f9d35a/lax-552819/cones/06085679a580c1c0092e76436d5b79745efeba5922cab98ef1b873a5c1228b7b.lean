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

structure Law (p : ℕ) where
  mass : Vector p → ℝ
  pos : ∀ x, 0 < mass x
  total : ∑ x, mass x = 1

def Full (P : Law p) (u : ℝ) : Prop := ∀ x, u ≤ P.mass x

def Sends (f : Index p) (P R Q : Law p) : Prop :=
  ∀ z, Q.mass z = ∑ x, P.mass x * R.mass (toggle f x z)

axiom preserved {p : ℕ} (f : Index p) (P R Q : Law p) (u : ℝ)
    (lower : Full R u) (send : Sends f P R Q) : Full Q u

end Lax552819.ColumnMasks
end
