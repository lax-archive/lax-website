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

-- Lax696206.SixLists
section
namespace Lax696206.SixLists

open Lax696206.Systems Lax696206.SlotLabels Lax696206.Gadgets

open Port Slot

variable {Y : Type}

/-- The six lists `Mul(a, b, c)` of an equation `ab = c`. -/
def sixLists (a b c : Y) : Language (Slot Y) :=
  {[port A, L a], [port B, L a], [port B, R b], [port C, R b], [port A, O c], [port C, O c]}

/-- The lists that a gadget permits: `Mul(a, b, c)` for the equation gadget of `ab = c`, and
`S Mul(e, e, e)` for the calibration gadget. -/
def lists {I : System Y} : Gadget I → Language (Slot Y)
  | Gadget.eqn a b c _ => sixLists a b c
  | Gadget.cal => ({[S]} : Language (Slot Y)) * sixLists I.unit I.unit I.unit

end Lax696206.SixLists
end

-- Lax696206.FirstLast
section
namespace Lax696206.FirstLast
end Lax696206.FirstLast
end

-- Lax696206.Blocks
section
namespace Lax696206.Blocks
end Lax696206.Blocks
end

-- Lax696206.SiblingPaths
section
namespace Lax696206.SiblingPaths
end Lax696206.SiblingPaths
end

-- Lax696206.DTDs
section
namespace Lax696206.DTDs
end Lax696206.DTDs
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

end Lax696206.RootLists
end

-- Lax696206.SystemDTD
section
namespace Lax696206.SystemDTD

open Lax696206.Systems Lax696206.DTDs Lax696206.SlotLabels Lax696206.Gadgets Lax696206.SixLists
  Lax696206.RootLists

variable {Y : Type}

/-- The alphabet `Σ = V ∪ D ∪ {r}` of the DTD of the system `I`. -/
inductive Label (I : System Y) : Type where
  /-- The root label `r`. -/
  | root : Label I
  /-- A slot label. -/
  | slot (v : Slot Y) : Label I
  /-- A gadget. -/
  | gadget (d : Gadget I) : Label I

/-- The content models of the DTD of the system `I`: `D*` for a slot label, the lists of the
gadget for a gadget, and the single list `W` for the root label. -/
def rules (I : System Y) : Label I → Language (Label I)
  | Label.slot _ => {w | ∀ x ∈ w, ∃ d, x = Label.gadget d}
  | Label.gadget d => {w | ∃ Z ∈ lists d, w = Z.map Label.slot}
  | Label.root => {(listW I).map Label.slot}

end Lax696206.SystemDTD
end

-- Lax696206.XmlEncoding
section
namespace Lax696206.XmlEncoding
end Lax696206.XmlEncoding
end

-- Lax696206.GadgetWords
section
namespace Lax696206.GadgetWords
end Lax696206.GadgetWords
end

-- Lax696206.Wrap
section
namespace Lax696206.Wrap
end Lax696206.Wrap
end

-- Lax696206.WhatTheProofUses
section
namespace Lax696206.WhatTheProofUses

open Lax696206.Systems Lax696206.Trees Lax696206.ChildLists Lax696206.XmlEncoding
  Lax696206.SlotLabels Lax696206.Gadgets Lax696206.SixLists Lax696206.RootLists
  Lax696206.SystemDTD Lax696206.SiblingPaths Lax696206.FirstLast Lax696206.Blocks
  Lax696206.GadgetWords Lax696206.Wrap

variable {Y : Type}

/-- Every slot label permits `D*`. -/
axiom rules_slot [Finite Y] (I : System Y) (v : Slot Y) :
    ({w | ∀ x ∈ w, ∃ d : Gadget I, x = Label.gadget d} : Language (Label I)) ≤
      rules I (Label.slot v)

end Lax696206.WhatTheProofUses
end
