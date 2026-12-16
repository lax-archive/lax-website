-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Group.Defs
import Mathlib.Data.Finite.Defs
import Mathlib.Data.Set.Defs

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

-- Lax696206.Solutions
section
namespace Lax696206.Solutions
end Lax696206.Solutions
end

-- Lax696206.MarkedVariable
section
namespace Lax696206.MarkedVariable

open Lax696206.Systems Lax696206.Solutions

/-- The assignment `g_y = 1` satisfies every condition of a solution but the last. -/
axiom one_satisfies_unit_and_eqs {Y G : Type} [Finite Y] [Group G] [Finite G] (I : System Y) :
    let g : Y → G := fun _ => 1
    g I.unit = 1 ∧ ∀ a b c, (a, b, c) ∈ I.eqs → g a * g b = g c

end Lax696206.MarkedVariable
end
