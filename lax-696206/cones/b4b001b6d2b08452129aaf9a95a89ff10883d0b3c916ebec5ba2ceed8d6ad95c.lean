-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Computability.Primrec.List
import Mathlib.Data.Set.Defs
import Mathlib.Order.Fin.Basic

-- Lax696206.Systems
section
namespace Lax696206.Systems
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

/-- A coded system is the tuple of its four components. -/
def systemCodeEquiv : SystemCode ≃ ℕ × ℕ × List (ℕ × ℕ × ℕ) × ℕ where
  toFun c := (c.maxVar, c.unit, c.eqs, c.marked)
  invFun x := ⟨x.1, x.2.1, x.2.2.1, x.2.2.2⟩
  left_inv := fun _ => rfl
  right_inv := fun _ => rfl

end Lax696206.SolvabilityProblem
end
