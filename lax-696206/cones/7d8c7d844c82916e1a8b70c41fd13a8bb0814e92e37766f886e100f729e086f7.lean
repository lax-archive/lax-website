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

-- Lax696206.FirstLast
section
namespace Lax696206.FirstLast

open Lax696206.Systems Lax696206.SlotLabels Lax696206.WiringEquations Lax696206.Gadgets
  Lax696206.SixLists

open Port Slot

variable {Y : Type}

/-- `First(d)`: the first letters of the lists of the gadget `d`. -/
def First {I : System Y} (d : Gadget I) : Set (Slot Y) :=
  {v | ∃ Z ∈ lists d, Z.head? = some v}

/-- `Last(d)`: the last letters of the lists of the gadget `d`. -/
def Last {I : System Y} (d : Gadget I) : Set (Slot Y) :=
  {v | ∃ Z ∈ lists d, Z.getLast? = some v}

end Lax696206.FirstLast
end

-- Lax696206.SiblingGraph
section
namespace Lax696206.SiblingGraph

open Lax696206.Systems Lax696206.SlotLabels Lax696206.Gadgets Lax696206.SixLists

variable {Y : Type}

/-- The edges `E` of the sibling graph `(V, E)` of the system `I`: the pairs `(v, v')` such that `vv'` is a factor of
a list of some gadget. -/
def E (I : System Y) : Set (Slot Y × Slot Y) :=
  {p | ∃ d : Gadget I, ∃ Z ∈ lists d, [p.1, p.2] <:+: Z}

end Lax696206.SiblingGraph
end

-- Lax696206.Blocks
section
namespace Lax696206.Blocks

open Lax696206.Systems Lax696206.SlotLabels Lax696206.Gadgets Lax696206.SiblingGraph
  Lax696206.FirstLast

variable {Y : Type}

/-- An entry, a sibling, or an exit, for a gadget and slot labels of the system `I`. -/
inductive Block (I : System Y) : Type where
  /-- The entry `[d v]`. -/
  | entry (d : Gadget I) (v : Slot Y) : Block I
  /-- The sibling `[v̄ v']`. -/
  | sibling (v v' : Slot Y) : Block I
  /-- The exit `[v̄ d̄]`. -/
  | exit (v : Slot Y) (d : Gadget I) : Block I

/-- The block alphabet `Ω`: the entries `[d v]` with `v ∈ First(d)`, the siblings `[v̄ v']`
with an edge `(v, v')` in `E`, and the exits `[v̄ d̄]` with `v ∈ Last(d)`. -/
def blocks (I : System Y) : Set (Block I) :=
  {ω | match ω with
    | Block.entry d v => v ∈ First d
    | Block.sibling v v' => (v, v') ∈ E I
    | Block.exit v d => v ∈ Last d}

/-- A block word: a word over the block alphabet `Ω`. -/
def IsBlockWord (I : System Y) (u : List (Block I)) : Prop :=
  ∀ ω ∈ u, ω ∈ blocks I

end Lax696206.Blocks
end

-- Lax696206.SiblingPaths
section
namespace Lax696206.SiblingPaths
end Lax696206.SiblingPaths
end

-- Lax696206.SiblingWords
section
namespace Lax696206.SiblingWords

open Lax696206.Systems Lax696206.SlotLabels Lax696206.SiblingPaths Lax696206.Blocks

variable {Y : Type}

/-- The word `β_Z` of the siblings of a word `Z = z₁ ⋯ zₘ` of slot labels:
`[z̄₁ z₂] ⋯ [z̄ₘ₋₁ zₘ]`. -/
def β (I : System Y) : List (Slot Y) → List (Block I)
  | v :: v' :: Z => Block.sibling v v' :: β I (v' :: Z)
  | _ => []

end Lax696206.SiblingWords
end

-- Lax696206.Weights
section
namespace Lax696206.Weights

/-- The weight of a word: the product of the weights of its letters in reading order. -/
def weight {Ω G : Type} [Monoid G] (wt : Ω → G) (u : List Ω) : G :=
  (u.map wt).prod

end Lax696206.Weights
end

-- Lax696206.PathWeights
section
namespace Lax696206.PathWeights

open Lax696206.Systems Lax696206.SlotLabels Lax696206.Blocks Lax696206.SiblingWords
  Lax696206.Weights

variable {Y : Type} {I : System Y} {G : Type} [Group G]

/-- The weight `μ(Z) = wt(β_Z)` of a word `Z` of slot labels. -/
def μ (wt : Block I → G) (Z : List (Slot Y)) : G :=
  weight wt (β I Z)

end Lax696206.PathWeights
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

-- Lax696206.WeightSeparator
section
namespace Lax696206.WeightSeparator

open Lax696206.Systems Lax696206.Blocks Lax696206.RootLists Lax696206.Weights
  Lax696206.PathWeights

variable {Y : Type}

/-- The language `K_wt = {u ∈ Ω* : wt(u) = μ(W)}`. -/
def Kwt {I : System Y} {G : Type} [Group G] (wt : Block I → G) : Language (Block I) :=
  {u | IsBlockWord I u ∧ weight wt u = μ wt (listW I)}

end Lax696206.WeightSeparator
end
