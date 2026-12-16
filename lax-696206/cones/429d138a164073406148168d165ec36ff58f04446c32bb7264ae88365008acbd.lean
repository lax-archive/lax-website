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

-- Lax696206.Trees
section
namespace Lax696206.Trees

/-- A `Σ`-tree over the alphabet `α`: a finite, ordered, unranked tree with nodes labelled
by `α`. -/
inductive Tree (α : Type) : Type where
  /-- The tree `a(F)`: an `a`-labelled root with the subtrees `F`, from left to right. -/
  | node (a : α) (F : List (Tree α)) : Tree α

/-- A forest: a finite, possibly empty, sequence of trees. -/
abbrev Forest (α : Type) : Type := List (Tree α)

variable {α : Type}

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

end Lax696206.SystemDTD
end

-- Lax696206.GadgetTrees
section
namespace Lax696206.GadgetTrees
end Lax696206.GadgetTrees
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

-- Lax696206.Tags
section
namespace Lax696206.Tags

/-- A tag over the alphabet `α`: an opening tag `a` or a closing tag `ā`. -/
inductive Tag (α : Type) : Type where
  /-- The opening tag `a`. -/
  | opening (a : α) : Tag α
  /-- The closing tag `ā`. -/
  | closing (a : α) : Tag α

end Lax696206.Tags
end

-- Lax696206.Spelling
section
namespace Lax696206.Spelling

open Lax696206.Systems Lax696206.Tags Lax696206.SystemDTD Lax696206.Blocks

variable {Y : Type} {I : System Y}

/-- The spelling of a block: its two tags. -/
def spelling : Block I → List (Tag (Label I))
  | Block.entry d v => [Tag.opening (Label.gadget d), Tag.opening (Label.slot v)]
  | Block.sibling v v' => [Tag.closing (Label.slot v), Tag.opening (Label.slot v')]
  | Block.exit v d => [Tag.closing (Label.slot v), Tag.closing (Label.gadget d)]

/-- The homomorphism `σ`: it replaces every block of a word by its spelling. -/
def σ (u : List (Block I)) : List (Tag (Label I)) :=
  u.flatMap spelling

end Lax696206.Spelling
end

-- Lax696206.XmlEncoding
section
namespace Lax696206.XmlEncoding

open Lax696206.Tags Lax696206.Trees

variable {α : Type}

mutual

/-- The XML encoding of a tree: `xml(a(F)) = a xml(F) ā`. -/
def xml : Tree α → List (Tag α)
  | Tree.node a F => [Tag.opening a] ++ xmlForest F ++ [Tag.closing a]

/-- The XML encoding of a forest: the concatenation of the encodings of its trees. -/
def xmlForest : Forest α → List (Tag α)
  | [] => []
  | T :: F => xml T ++ xmlForest F

end

end Lax696206.XmlEncoding
end

-- Lax696206.GadgetWords
section
namespace Lax696206.GadgetWords
end Lax696206.GadgetWords
end

-- Lax696206.Documents
section
namespace Lax696206.Documents
end Lax696206.Documents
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

/-- The assignment that sends `e` to `1` and `x` to `-1` in the group `{1, -1}`. -/
def signs : Var → ℤˣ
  | Var.e => 1
  | Var.x => -1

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

/-- The gadget tree `d(A(), L_x())`. -/
def gadgetTree : Tree (Label system) :=
  Tree.node (Label.gadget d)
    [Tree.node (Label.slot (port A)) [], Tree.node (Label.slot (L Var.x)) []]

/-- The tree `T_P = r(S(d(A(), L_x())), B(), L_x())`. -/
def treeP : Tree (Label system) :=
  Tree.node Label.root [Tree.node (Label.slot S) [gadgetTree],
    Tree.node (Label.slot (port B)) [], Tree.node (Label.slot (L Var.x)) []]

end Lax696206.RunningDocuments
end

-- Lax696206.Wrap
section
namespace Lax696206.Wrap

open Lax696206.Systems Lax696206.Tags Lax696206.SlotLabels Lax696206.SystemDTD
  Lax696206.Blocks Lax696206.Spelling

variable {Y : Type}

/-- The word `wrap(u) = r S σ(u) L̄_t r̄`. -/
def wrap (I : System Y) (u : List (Block I)) : List (Tag (Label I)) :=
  [Tag.opening Label.root, Tag.opening (Label.slot Slot.S)] ++ σ u ++
    [Tag.closing (Label.slot (Slot.L I.marked)), Tag.closing Label.root]

end Lax696206.Wrap
end

-- Lax696206.RunningBodies
section
namespace Lax696206.RunningBodies
end Lax696206.RunningBodies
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
end Lax696206.Certificate
end

-- Lax696206.Positions
section
namespace Lax696206.Positions
end Lax696206.Positions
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

end Lax696206.RunningWeights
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

-- Lax696206.RunningValidator
section
namespace Lax696206.RunningValidator

open Lax696206.RunningExample Lax696206.XmlEncoding Lax696206.RootLists
  Lax696206.SiblingWords Lax696206.Weights Lax696206.PathWeights Lax696206.Wrap
  Lax696206.WeightSeparator Lax696206.RunningDocuments Lax696206.RunningBodies
  Lax696206.RunningWeights

/-- The validator rejects the encoding of `T_P`. -/
axiom not_exists_wrap_eq_xml_treeP : ¬ ∃ u ∈ Kwt wt, wrap system u = xml treeP

end Lax696206.RunningValidator
end
