-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Group.Defs
import Mathlib.Algebra.GroupWithZero.Units.Fintype
import Mathlib.Computability.DFA
import Mathlib.Computability.Language
import Mathlib.Data.Finite.Defs
import Mathlib.Data.List.Chain
import Mathlib.Data.List.Infix
import Mathlib.Data.Set.Basic
import Mathlib.Data.Set.Defs
import Mathlib.Data.Set.Function
import Mathlib.GroupTheory.OrderOfElement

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

-- Lax696206.WiringEquations
section
namespace Lax696206.WiringEquations

open Lax696206.Systems

variable {Y : Type}

/-- The set `𝓡†`: the equations of the system and the wiring equations `ye = y` and `ey = y` of
every variable `y`. -/
def eqsPlus (I : System Y) : Set (Y × Y × Y) :=
  I.eqs ∪ {q | ∃ y, q = (y, I.unit, y) ∨ q = (I.unit, y, y)}

end Lax696206.WiringEquations
end

-- Lax696206.Gadgets
section
namespace Lax696206.Gadgets
end Lax696206.Gadgets
end

-- Lax696206.SixLists
section
namespace Lax696206.SixLists
end Lax696206.SixLists
end

-- Lax696206.Blocks
section
namespace Lax696206.Blocks
end Lax696206.Blocks
end

-- Lax696206.RootLists
section
namespace Lax696206.RootLists
end Lax696206.RootLists
end

-- Lax696206.NeutralityEquations
section
namespace Lax696206.NeutralityEquations
end Lax696206.NeutralityEquations
end

-- Lax696206.Solutions
section
namespace Lax696206.Solutions
end Lax696206.Solutions
end

-- Lax696206.RunningExample
section
namespace Lax696206.RunningExample
end Lax696206.RunningExample
end

-- Lax696206.PathWeights
section
namespace Lax696206.PathWeights
end Lax696206.PathWeights
end

-- Lax696206.Values
section
namespace Lax696206.Values
end Lax696206.Values
end

-- Lax696206.WiringAndCalibrationAreNeeded
section
namespace Lax696206.WiringAndCalibrationAreNeeded

open Lax696206.Systems Lax696206.Solutions Lax696206.RunningExample Lax696206.WiringEquations
  Lax696206.Gadgets Lax696206.SixLists Lax696206.RootLists Lax696206.Blocks
  Lax696206.PathWeights Lax696206.NeutralityEquations Lax696206.Values

/-- The system with `Y = {e}`, no equations, and `t = e`. -/
def unitSystem : System Unit where
  unit := ()
  eqs := ∅
  marked := ()

/-- The only equation of `𝓡†` is the wiring equation `ee = e`. -/
axiom eqsPlus_unitSystem : eqsPlus unitSystem = {((), (), ())}

end Lax696206.WiringAndCalibrationAreNeeded
end
