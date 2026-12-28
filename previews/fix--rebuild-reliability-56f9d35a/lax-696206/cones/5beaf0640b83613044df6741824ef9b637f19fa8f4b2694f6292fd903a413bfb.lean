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

-- Lax696206.PortComparisons
section
namespace Lax696206.PortComparisons
end Lax696206.PortComparisons
end

-- Lax696206.FirstLast
section
namespace Lax696206.FirstLast
end Lax696206.FirstLast
end

-- Lax696206.SiblingGraph
section
namespace Lax696206.SiblingGraph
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

-- Lax696206.Values
section
namespace Lax696206.Values

open Lax696206.Systems Lax696206.SlotLabels Lax696206.Blocks Lax696206.PathWeights

open Port Slot

variable {Y : Type} {I : System Y} {G : Type} [Group G]

/-- The value `g^L_y` at the role copy `L_y`. -/
def valL (wt : Block I → G) (y : Y) : G :=
  μ wt [S, port A, L y] * (μ wt [S, port B, L y])⁻¹

/-- The value `g^R_y` at the role copy `R_y`. -/
def valR (wt : Block I → G) (y : Y) : G :=
  μ wt [S, port B, R y] * (μ wt [S, port C, R y])⁻¹

/-- The value `g^O_y` at the role copy `O_y`. -/
def valO (wt : Block I → G) (y : Y) : G :=
  μ wt [S, port A, O y] * (μ wt [S, port C, O y])⁻¹

end Lax696206.Values
end

-- Lax696206.ComparisonValues
section
namespace Lax696206.ComparisonValues

open Lax696206.Systems Lax696206.SlotLabels Lax696206.WiringEquations Lax696206.Gadgets
  Lax696206.PortComparisons Lax696206.Blocks Lax696206.PathWeights Lax696206.Values

open Port Slot

variable {Y : Type}

/-- The value of the comparison of `p` with `p'` at `v`: `μ(S p v) μ(S p' v)⁻¹`. -/
def value {I : System Y} {G : Type} [Group G] (wt : Block I → G) (p p' : Port) (v : Slot Y) :
    G :=
  μ wt [S, port p, v] * (μ wt [S, port p', v])⁻¹

/-- The values at the role copies of `y` are the values of the comparisons of `A` with `B` at
`L_y`, of `B` with `C` at `R_y`, and of `A` with `C` at `O_y`. -/
axiom val_eq_value [Finite Y] (I : System Y) {G : Type} [Group G] (wt : Block I → G) (y : Y) :
    valL wt y = value wt A B (L y) ∧ valR wt y = value wt B C (R y) ∧
    valO wt y = value wt A C (O y)

end Lax696206.ComparisonValues
end
