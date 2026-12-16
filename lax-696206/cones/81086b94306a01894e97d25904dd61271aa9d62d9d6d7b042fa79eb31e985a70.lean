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

/-- The three ports. -/
inductive Port : Type where
  /-- The port `A`. -/
  | A : Port
  /-- The port `B`. -/
  | B : Port
  /-- The port `C`. -/
  | C : Port

/-- The slot labels over the variables `Y`. -/
inductive Slot (Y : Type) : Type where
  /-- The start label `S`. -/
  | S : Slot Y
  /-- A port, as a slot label. -/
  | port (p : Port) : Slot Y
  /-- The role copy `L_y` of the variable `y` as a left factor. -/
  | L (y : Y) : Slot Y
  /-- The role copy `R_y` of the variable `y` as a right factor. -/
  | R (y : Y) : Slot Y
  /-- The role copy `O_y` of the variable `y` as an output. -/
  | O (y : Y) : Slot Y

end Lax696206.SlotLabels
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

open Lax696206.Systems Lax696206.SlotLabels

open Port Slot

variable {Y : Type}

/-- The wanted root list `W = S A L_t`. -/
def listW (I : System Y) : List (Slot Y) :=
  [S, port A, L I.marked]

/-- The prohibited root list `P = S B L_t`. -/
def listP (I : System Y) : List (Slot Y) :=
  [S, port B, L I.marked]

end Lax696206.RootLists
end

-- Lax696206.WiringEquations
section
namespace Lax696206.WiringEquations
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

open Lax696206.Systems Lax696206.SlotLabels Lax696206.SiblingGraph

variable {Y : Type}

/-- The word `Z` leads from `v` to `v'`: its first letter is `v` and its last letter is `v'`. -/
def LeadsFromTo (Z : List (Slot Y)) (v v' : Slot Y) : Prop :=
  Z.head? = some v ∧ Z.getLast? = some v'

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

/-- Both root lists start with `S` and end with `L_t`. -/
axiom leadsFromTo_rootLists [Finite Y] (I : System Y) :
    LeadsFromTo (listW I) S (L I.marked) ∧ LeadsFromTo (listP I) S (L I.marked)

end Lax696206.ShapeOfTheRootLists
end
