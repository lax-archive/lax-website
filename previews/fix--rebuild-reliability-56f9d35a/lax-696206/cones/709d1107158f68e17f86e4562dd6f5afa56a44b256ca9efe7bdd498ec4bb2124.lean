-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Computability.Primrec.List
import Mathlib.Data.Set.Defs
import Mathlib.Order.Fin.Basic

-- Lax696206.Systems
section
namespace Lax696206.Systems

/-- A system of equations over the variables `Y`. -/
structure System (Y : Type) where
  /-- The unit variable `e`. -/
  unit : Y
  /-- The equations: the triple `(a, b, c)` is the equation `ab = c`. -/
  eqs : Set (Y × Y × Y)
  /-- The marked variable `t`. -/
  marked : Y

end Lax696206.Systems
end

-- Lax696206.SolvabilityProblem
section
namespace Lax696206.SolvabilityProblem

open Lax696206.Systems

/-- A coded system over the variables `0, …, n`. -/
structure SystemCode where
  /-- The largest variable `n`. -/
  maxVar : ℕ
  /-- The unit variable. -/
  unit : ℕ
  /-- The equations: the triple `(a, b, c)` is the equation `ab = c`. -/
  eqs : List (ℕ × ℕ × ℕ)
  /-- The marked variable. -/
  marked : ℕ

/-- The system over the variables `0, …, n` described by a code. -/
def SystemCode.toSystem (c : SystemCode) : System (Fin (c.maxVar + 1)) where
  unit := Fin.clamp c.unit c.maxVar
  eqs := {e | ∃ a b d, (a, b, d) ∈ c.eqs ∧
    e = (Fin.clamp a c.maxVar, Fin.clamp b c.maxVar, Fin.clamp d c.maxVar)}
  marked := Fin.clamp c.marked c.maxVar

end Lax696206.SolvabilityProblem
end
