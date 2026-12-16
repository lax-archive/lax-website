-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Group.Defs
import Mathlib.Computability.Language
import Mathlib.Data.Finite.Defs
import Mathlib.Data.List.Chain
import Mathlib.Data.List.Infix
import Mathlib.Data.Set.Basic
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

-- Lax696206.PortComparisons
section
namespace Lax696206.PortComparisons

open Lax696206.Systems Lax696206.SlotLabels Lax696206.Gadgets Lax696206.SixLists

open Slot

variable {Y : Type} {I : System Y}

/-- The list through the port `p` that ends with `v`: `p v` in an equation gadget, and `S p v`
in the calibration gadget. -/
def through (d : Gadget I) (p : Port) (v : Slot Y) : List (Slot Y) :=
  match d with
  | Gadget.eqn _ _ _ _ => [port p, v]
  | Gadget.cal => [S, port p, v]

/-- The ports `p` and `p'` are different, and the gadget `d` permits the two lists of the
comparison of `p` with `p'` at `v`. -/
def IsComparison (d : Gadget I) (p p' : Port) (v : Slot Y) : Prop :=
  p ≠ p' ∧ through d p v ∈ lists d ∧ through d p' v ∈ lists d

end Lax696206.PortComparisons
end

-- Lax696206.Blocks
section
namespace Lax696206.Blocks
end Lax696206.Blocks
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

-- Lax696206.ComparisonValues
section
namespace Lax696206.ComparisonValues

open Lax696206.Systems Lax696206.SlotLabels Lax696206.WiringEquations Lax696206.Gadgets
  Lax696206.PortComparisons Lax696206.Blocks Lax696206.PathWeights Lax696206.Values

open Port Slot

variable {Y : Type}

/-- The gadget of `ab = c` compares `A` with `B` at `L_a`, `B` with `C` at `R_b`, and `A`
with `C` at `O_c`. -/
axiom isComparison_eqn [Finite Y] (I : System Y) (a b c : Y) (h : (a, b, c) ∈ eqsPlus I) :
    IsComparison (Gadget.eqn a b c h : Gadget I) A B (L a) ∧
    IsComparison (Gadget.eqn a b c h : Gadget I) B C (R b) ∧
    IsComparison (Gadget.eqn a b c h : Gadget I) A C (O c)

end Lax696206.ComparisonValues
end
