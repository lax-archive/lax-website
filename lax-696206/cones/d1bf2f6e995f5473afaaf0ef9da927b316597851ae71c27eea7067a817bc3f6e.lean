-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Computability.DFA
import Mathlib.Computability.Language
import Mathlib.Data.Finite.Defs
import Mathlib.Data.List.Chain
import Mathlib.Data.List.Infix
import Mathlib.Data.Set.Basic
import Mathlib.Data.Set.Defs
import Mathlib.Data.Set.Function

-- Lax696206.DTDs
section
namespace Lax696206.DTDs
end Lax696206.DTDs
end

-- Lax696206.SlotLabels
section
namespace Lax696206.SlotLabels
end Lax696206.SlotLabels

namespace Lax696206.SlotLabels.Port
end Lax696206.SlotLabels.Port

namespace Lax696206.SlotLabels.Slot
end Lax696206.SlotLabels.Slot
end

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

-- Lax696206.RootLists
section
namespace Lax696206.RootLists
end Lax696206.RootLists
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

-- Lax696206.SystemDTD
section
namespace Lax696206.SystemDTD
end Lax696206.SystemDTD
end

-- Lax696206.SiblingGraph
section
namespace Lax696206.SiblingGraph
end Lax696206.SiblingGraph
end

-- Lax696206.Blocks
section
namespace Lax696206.Blocks
end Lax696206.Blocks
end

-- Lax696206.Wrap
section
namespace Lax696206.Wrap
end Lax696206.Wrap
end

-- Lax696206.BlockChecks
section
namespace Lax696206.BlockChecks
end Lax696206.BlockChecks
end

-- Lax696206.SiblingPaths
section
namespace Lax696206.SiblingPaths
end Lax696206.SiblingPaths
end

-- Lax696206.SiblingWords
section
namespace Lax696206.SiblingWords
end Lax696206.SiblingWords
end

-- Lax696206.ShapeOfTheRootLists
section
namespace Lax696206.ShapeOfTheRootLists

open Lax696206.Systems Lax696206.DTDs Lax696206.SlotLabels Lax696206.WiringEquations
  Lax696206.Gadgets Lax696206.SixLists Lax696206.RootLists Lax696206.SystemDTD
  Lax696206.SiblingPaths Lax696206.Blocks Lax696206.SiblingWords Lax696206.Wrap
  Lax696206.BlockChecks Lax696206.SiblingGraph

open Port Slot

variable {Y : Type}

/-- The set `𝓡†` does not depend on the marked variable. -/
axiom eqsPlus_marked [Finite Y] (I : System Y) (t' : Y) :
    eqsPlus { I with marked := t' } = eqsPlus I

end Lax696206.ShapeOfTheRootLists
end
