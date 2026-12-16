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
import Mathlib.SetTheory.Cardinal.Finite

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

-- Lax696206.SystemDTD
section
namespace Lax696206.SystemDTD
end Lax696206.SystemDTD
end

-- Lax696206.Tags
section
namespace Lax696206.Tags
end Lax696206.Tags
end

-- Lax696206.Spelling
section
namespace Lax696206.Spelling
end Lax696206.Spelling
end

-- Lax696206.Trees
section
namespace Lax696206.Trees
end Lax696206.Trees
end

-- Lax696206.XmlEncoding
section
namespace Lax696206.XmlEncoding
end Lax696206.XmlEncoding
end

-- Lax696206.GadgetWords
section
namespace Lax696206.GadgetWords

open Lax696206.Systems Lax696206.Tags Lax696206.Trees Lax696206.XmlEncoding
  Lax696206.SlotLabels Lax696206.Gadgets Lax696206.SixLists Lax696206.SystemDTD
  Lax696206.Blocks Lax696206.Spelling Lax696206.SiblingWords

variable {Y : Type} {I : System Y}

/-- The block word `γ_{d,Z} = [d z₁] β_Z [z̄ₘ d̄]` of a gadget `d` and a word
`Z = z₁ ⋯ zₘ`. -/
def γ (d : Gadget I) (Z : List (Slot Y)) : List (Block I) :=
  match Z.head?, Z.getLast? with
  | some z₁, some zₘ => Block.entry d z₁ :: β I Z ++ [Block.exit zₘ d]
  | _, _ => []

end Lax696206.GadgetWords
end

-- Lax696206.Weights
section
namespace Lax696206.Weights

/-- The weight of a word: the product of the weights of its letters in reading order. -/
def weight {Ω G : Type} [Monoid G] (wt : Ω → G) (u : List Ω) : G :=
  (u.map wt).prod

end Lax696206.Weights
end

-- Lax696206.NeutralityEquations
section
namespace Lax696206.NeutralityEquations

open Lax696206.Systems Lax696206.SlotLabels Lax696206.Gadgets Lax696206.SixLists
  Lax696206.Blocks Lax696206.GadgetWords Lax696206.Weights

variable {Y : Type} {I : System Y} {G : Type} [Group G]

/-- The neutrality equation `wt(γ_{d,Z}) = 1` of a gadget `d` and a list `Z`. -/
def NeutralityEq (wt : Block I → G) (d : Gadget I) (Z : List (Slot Y)) : Prop :=
  weight wt (γ d Z) = 1

/-- The weights satisfy the neutrality equations of the gadget `d`: one for every list `Z` of
`d`. -/
def SatisfiesNeutralityAt (wt : Block I → G) (d : Gadget I) : Prop :=
  ∀ Z ∈ lists d, NeutralityEq wt d Z

/-- The weights satisfy all neutrality equations: those of every gadget `d`. -/
def SatisfiesNeutrality (wt : Block I → G) : Prop :=
  ∀ d : Gadget I, SatisfiesNeutralityAt wt d

end Lax696206.NeutralityEquations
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

-- Lax696206.Certificate
section
namespace Lax696206.Certificate

open Lax696206.Systems Lax696206.Blocks Lax696206.RootLists Lax696206.PathWeights
  Lax696206.NeutralityEquations

variable {Y : Type} {I : System Y}

/-- The weights `wt`, in the finite group `G`, form a certificate: they satisfy all neutrality
equations and distinguish the root lists. -/
def IsCertificate {G : Type} [Group G] [Finite G] (wt : Block I → G) : Prop :=
  SatisfiesNeutrality wt ∧ μ wt (listW I) ≠ μ wt (listP I)

end Lax696206.Certificate
end

-- Lax696206.Positions
section
namespace Lax696206.Positions
end Lax696206.Positions
end

-- Lax696206.Solutions
section
namespace Lax696206.Solutions
end Lax696206.Solutions
end

-- Lax696206.CertificateOfASolution
section
namespace Lax696206.CertificateOfASolution

open Lax696206.Systems Lax696206.Solutions Lax696206.SlotLabels Lax696206.WiringEquations
  Lax696206.Gadgets Lax696206.RootLists Lax696206.Blocks Lax696206.GadgetWords
  Lax696206.Weights Lax696206.PathWeights Lax696206.NeutralityEquations
  Lax696206.Certificate Lax696206.Positions

open Port Slot

variable {Y : Type}

/-- The weights built from a family `g` of group elements. Siblings: `[Ā L_y]`, `[B̄ R_y]` and
`[Ā O_y]` get `g y`, all others `1`. The gadget of `ab = c`: its entries at `A`, `B`, `C` get
`1`, `g a`, `g c`, and its exits at `L_a`, `R_b`, `O_c` get `(g a)⁻¹`, `(g c)⁻¹`,
`(g c)⁻¹`.
The calibration gadget: its entry and its exits get `1`. -/
def certificateOf (I : System Y) {G : Type} [Group G] (g : Y → G) : Block I → G
  | Block.sibling (port A) (L y) => g y
  | Block.sibling (port B) (R y) => g y
  | Block.sibling (port A) (O y) => g y
  | Block.sibling _ _ => 1
  | Block.entry (Gadget.eqn a _ _ _) (port B) => g a
  | Block.entry (Gadget.eqn _ _ c _) (port C) => g c
  | Block.entry _ _ => 1
  | Block.exit (L _) (Gadget.eqn a _ _ _) => (g a)⁻¹
  | Block.exit (R _) (Gadget.eqn _ _ c _) => (g c)⁻¹
  | Block.exit (O _) (Gadget.eqn _ _ c _) => (g c)⁻¹
  | Block.exit _ _ => 1

end Lax696206.CertificateOfASolution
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

/-- The assignment that sends `e` to `1` and `x` to `-1` in the group `{1, -1}`. -/
def signs : Var → ℤˣ
  | Var.e => 1
  | Var.x => -1

end Lax696206.RunningExample
end

-- Lax696206.RunningDocuments
section
namespace Lax696206.RunningDocuments
end Lax696206.RunningDocuments
end

-- Lax696206.RunningWeights
section
namespace Lax696206.RunningWeights

open Lax696206.RunningExample Lax696206.SlotLabels Lax696206.RootLists Lax696206.Blocks
  Lax696206.GadgetWords Lax696206.Weights Lax696206.PathWeights Lax696206.Certificate
  Lax696206.Positions Lax696206.RunningDocuments Lax696206.CertificateOfASolution

open Port Slot

/-- The certificate built from the solution `x ↦ -1`. -/
def wt : Block system → ℤˣ :=
  certificateOf system signs

/-- The weights `wt` form a certificate. -/
axiom isCertificate_wt : IsCertificate wt

end Lax696206.RunningWeights
end
