-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Group.Defs
import Mathlib.Computability.DFA
import Mathlib.Computability.Language
import Mathlib.Computability.Partrec
import Mathlib.Computability.Primrec.List
import Mathlib.Data.Finite.Defs
import Mathlib.Data.Set.Basic
import Mathlib.Data.Set.Defs
import Mathlib.Order.Fin.Basic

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

-- Lax696206.Solutions
section
namespace Lax696206.Solutions

open Lax696206.Systems

variable {Y : Type}

/-- The assignment `g` is a solution of the system `I` in the finite group `G`. -/
def IsSolution {G : Type} [Group G] [Finite G] (I : System Y) (g : Y → G) : Prop :=
  g I.unit = 1 ∧ (∀ a b c, (a, b, c) ∈ I.eqs → g a * g b = g c) ∧ g I.marked ≠ 1

/-- The system `I` has a solution in some finite group. -/
def HasSolutionInFiniteGroup (I : System Y) : Prop :=
  ∃ (G : Type) (_ : Group G) (_ : Finite G) (g : Y → G), IsSolution I g

end Lax696206.Solutions
end

-- Lax696206.SolvabilityProblem
section
namespace Lax696206.SolvabilityProblem
end Lax696206.SolvabilityProblem
end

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

/-- The label of the root of a tree. -/
def Tree.label : Tree α → α
  | Tree.node a _ => a

/-- The subtrees of the root of a tree, from left to right. -/
def Tree.children : Tree α → Forest α
  | Tree.node _ F => F

/-- `Subtree S T`: the tree `S` is the subtree of `T` rooted at some node of `T`. -/
inductive Subtree : Tree α → Tree α → Prop
  /-- The subtree rooted at the root is the tree itself. -/
  | root (T : Tree α) : Subtree T T
  /-- A subtree of a child `T` of the root of `a(F)` is a subtree of `a(F)`. -/
  | child {S T : Tree α} {a : α} {F : Forest α} (hT : T ∈ F) (hS : Subtree S T) :
      Subtree S (Tree.node a F)

end Lax696206.Trees
end

-- Lax696206.ChildLists
section
namespace Lax696206.ChildLists

open Lax696206.Trees

variable {α : Type}

/-- The child list of the root of a tree: the labels of its children, from left to right. -/
def childList (T : Tree α) : List α :=
  T.children.map Tree.label

end Lax696206.ChildLists
end

-- Lax696206.DTDs
section
namespace Lax696206.DTDs

/-- A DTD over the alphabet `α`. -/
structure DTD (α : Type) where
  /-- The root label `r`. -/
  root : α
  /-- The content model `𝗋_a` of each label `a`. -/
  content : α → Language α
  /-- Every content model is regular. -/
  regular : ∀ a, (content a).IsRegular

end Lax696206.DTDs
end

-- Lax696206.LocalValidity
section
namespace Lax696206.LocalValidity

open Lax696206.Trees Lax696206.ChildLists Lax696206.DTDs

variable {α : Type}

/-- A tree is locally valid for a DTD if, at each of its nodes, the child list belongs to the
content model of the label. -/
def LocallyValid (τ : DTD α) (T : Tree α) : Prop :=
  ∀ S, Subtree S T → childList S ∈ τ.content S.label

end Lax696206.LocalValidity
end

-- Lax696206.Documents
section
namespace Lax696206.Documents

open Lax696206.Trees Lax696206.DTDs Lax696206.LocalValidity

variable {α : Type}

/-- The tree language `Doc(τ)` of the documents of `τ`: the locally valid trees with root
label `r`. -/
def Doc (τ : DTD α) : Set (Tree α) :=
  {T | LocallyValid τ T ∧ T.label = τ.root}

end Lax696206.Documents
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

/-- The language `xml(𝒯)` of the encodings of the trees of a tree language `𝒯`. -/
def xmlSet (𝒯 : Set (Tree α)) : Language (Tag α) :=
  {w | ∃ T ∈ 𝒯, xml T = w}

/-- The language `XML_Σ` of the encodings of all trees. -/
def XMLS : Language (Tag α) :=
  {w | ∃ T : Tree α, xml T = w}

end Lax696206.XmlEncoding
end

-- Lax696206.Validators
section
namespace Lax696206.Validators
end Lax696206.Validators
end

-- Lax696206.XmlStreamability
section
namespace Lax696206.XmlStreamability

open Lax696206.Tags Lax696206.Trees Lax696206.XmlEncoding

variable {α : Type}

/-- A tree language `𝒯` is XML-streamable if some regular language `L` satisfies
`L ∩ XML_Σ = xml(𝒯)`. -/
def XmlStreamable (𝒯 : Set (Tree α)) : Prop :=
  ∃ L : Language (Tag α), L.IsRegular ∧ L ⊓ XMLS = xmlSet 𝒯

end Lax696206.XmlStreamability
end

-- Lax696206.StreamableDTDs
section
namespace Lax696206.StreamableDTDs

open Lax696206.Tags Lax696206.DTDs Lax696206.Documents Lax696206.XmlStreamability
  Lax696206.Validators

variable {α : Type}

/-- A DTD is XML-streamable if the tree language of its documents is. -/
def XmlStreamableDTD (τ : DTD α) : Prop :=
  XmlStreamable (Doc τ)

end Lax696206.StreamableDTDs
end

-- Lax696206.StreamabilityProblem
section
namespace Lax696206.StreamabilityProblem
end Lax696206.StreamabilityProblem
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

/-- The content models of the DTD of the system `I`: `D*` for a slot label, the lists of the
gadget for a gadget, and the single list `W` for the root label. -/
def rules (I : System Y) : Label I → Language (Label I)
  | Label.slot _ => {w | ∀ x ∈ w, ∃ d, x = Label.gadget d}
  | Label.gadget d => {w | ∃ Z ∈ lists d, w = Z.map Label.slot}
  | Label.root => {(listW I).map Label.slot}

/-- `τ` is the DTD `τ_𝓘` of the system `I`: its root label is `r`, and its content models are
those of `rules I`. -/
def IsDTDOf (I : System Y) (τ : DTD (Label I)) : Prop :=
  τ.root = Label.root ∧ τ.content = rules I

end Lax696206.SystemDTD
end

-- Lax696206.MainEquivalence
section
namespace Lax696206.MainEquivalence

open Lax696206.Systems Lax696206.Solutions Lax696206.SolvabilityProblem Lax696206.DTDs
  Lax696206.StreamableDTDs Lax696206.StreamabilityProblem Lax696206.SystemDTD

/-- The DTD of a system is XML-streamable if and only if the system has a solution in some
finite group. -/
axiom xmlStreamable_iff_hasSolution {Y : Type} [Finite Y] (I : System Y)
    (τ : DTD (Label I)) (hτ : IsDTDOf I τ) :
    XmlStreamableDTD τ ↔ HasSolutionInFiniteGroup I

end Lax696206.MainEquivalence
end
