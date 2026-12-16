-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Group.Defs
import Mathlib.Algebra.GroupWithZero.Units.Fintype
import Mathlib.Computability.DFA
import Mathlib.Computability.Language
import Mathlib.Data.Finite.Defs
import Mathlib.Data.Set.Basic
import Mathlib.Data.Set.Defs
import Mathlib.GroupTheory.OrderOfElement
import Mathlib.SetTheory.Cardinal.Finite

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
end Lax696206.Systems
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

end Lax696206.RunningExample
end

-- Lax696206.RunningDocuments
section
namespace Lax696206.RunningDocuments
end Lax696206.RunningDocuments
end

-- Lax696206.DTDOfTheRunningExampleInFull
section
namespace Lax696206.DTDOfTheRunningExampleInFull

open Lax696206.Systems Lax696206.RunningExample Lax696206.SlotLabels Lax696206.WiringEquations
  Lax696206.Gadgets Lax696206.SixLists Lax696206.SystemDTD Lax696206.RunningDocuments

open Port Slot

/-- `V = {S, A, B, C, L_x, R_x, O_x, L_e, R_e, O_e}`. -/
axiom univ_slot : (Set.univ : Set (Slot Var)) =
    {S, port A, port B, port C, L Var.x, R Var.x, O Var.x, L Var.e, R Var.e, O Var.e}

end Lax696206.DTDOfTheRunningExampleInFull
end
