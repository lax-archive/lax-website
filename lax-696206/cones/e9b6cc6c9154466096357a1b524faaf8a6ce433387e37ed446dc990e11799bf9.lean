-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Group.Defs
import Mathlib.Algebra.GroupWithZero.Units.Fintype
import Mathlib.Data.Finite.Defs
import Mathlib.Data.Set.Defs
import Mathlib.GroupTheory.OrderOfElement

-- Lax696206.Systems
section
namespace Lax696206.Systems
end Lax696206.Systems
end

-- Lax696206.Solutions
section
namespace Lax696206.Solutions
end Lax696206.Solutions
end

-- Lax696206.RunningExample
section
namespace Lax696206.RunningExample

open Lax696206.Systems Lax696206.Solutions

/-- The variables `e` and `x`. -/
inductive Var : Type where
  /-- The unit variable `e`. -/
  | e : Var
  /-- The variable `x`. -/
  | x : Var

/-- The assignment that sends `e` to `1` and `x` to `-1` in the group `{1, -1}`. -/
def signs : Var → ℤˣ
  | Var.e => 1
  | Var.x => -1

end Lax696206.RunningExample
end
