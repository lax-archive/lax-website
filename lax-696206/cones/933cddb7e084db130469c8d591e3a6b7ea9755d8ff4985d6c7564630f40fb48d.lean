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

-- Lax696206.Trees
section
namespace Lax696206.Trees
end Lax696206.Trees
end

-- Lax696206.ChildLists
section
namespace Lax696206.ChildLists
end Lax696206.ChildLists
end

-- Lax696206.DTDs
section
namespace Lax696206.DTDs
end Lax696206.DTDs
end

-- Lax696206.Documents
section
namespace Lax696206.Documents
end Lax696206.Documents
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

open Lax696206.Systems Lax696206.WiringEquations

variable {Y : Type}

/-- The gadgets of the system `I`. -/
inductive Gadget (I : System Y) : Type where
  /-- The equation gadget of an equation `ab = c` of `𝓡†`. -/
  | eqn (a b c : Y) (h : (a, b, c) ∈ eqsPlus I) : Gadget I
  /-- The calibration gadget `d₀`. -/
  | cal : Gadget I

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

-- Lax696206.GadgetTrees
section
namespace Lax696206.GadgetTrees
end Lax696206.GadgetTrees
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

/-- The system with `Y = {e, x}`, `𝓡 = {xx = e}` and `t = x`. -/
def system : System Var where
  unit := Var.e
  eqs := {(Var.x, Var.x, Var.e)}
  marked := Var.x

end Lax696206.RunningExample
end

-- Lax696206.RunningDocuments
section
namespace Lax696206.RunningDocuments

open Lax696206.Systems Lax696206.RunningExample Lax696206.Trees Lax696206.ChildLists
  Lax696206.DTDs Lax696206.Documents Lax696206.SlotLabels Lax696206.WiringEquations
  Lax696206.Gadgets Lax696206.SixLists Lax696206.SystemDTD Lax696206.GadgetTrees

open Port Slot

/-- The gadget `d` of the equation `xx = e`. -/
def d : Gadget system :=
  Gadget.eqn Var.x Var.x Var.e (Or.inl rfl)

end Lax696206.RunningDocuments
end

-- Lax696206.DTDOfTheRunningExampleInFull
section
namespace Lax696206.DTDOfTheRunningExampleInFull

open Lax696206.Systems Lax696206.RunningExample Lax696206.SlotLabels Lax696206.WiringEquations
  Lax696206.Gadgets Lax696206.SixLists Lax696206.SystemDTD Lax696206.RunningDocuments

open Port Slot

/-- The gadget `d_{xe=x}` of the wiring equation `xe = x`. -/
def dxe : Gadget system :=
  Gadget.eqn Var.x Var.e Var.x (Or.inr ⟨Var.x, Or.inl rfl⟩)

/-- The gadget `d_{ex=x}` of the wiring equation `ex = x`. -/
def dex : Gadget system :=
  Gadget.eqn Var.e Var.x Var.x (Or.inr ⟨Var.x, Or.inr rfl⟩)

/-- The gadget `d_{ee=e}` of the wiring equation `ee = e`. -/
def dee : Gadget system :=
  Gadget.eqn Var.e Var.e Var.e (Or.inr ⟨Var.e, Or.inl rfl⟩)

/-- `D = {d, d_{xe=x}, d_{ex=x}, d_{ee=e}, d₀}`. -/
axiom univ_gadget : (Set.univ : Set (Gadget system)) = {d, dxe, dex, dee, Gadget.cal}

end Lax696206.DTDOfTheRunningExampleInFull
end
