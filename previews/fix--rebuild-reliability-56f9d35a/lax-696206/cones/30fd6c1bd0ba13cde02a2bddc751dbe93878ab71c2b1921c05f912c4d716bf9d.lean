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

/-- The DTD of the system `I` has a certificate. -/
def HasCertificate (I : System Y) : Prop :=
  ∃ (G : Type) (_ : Group G) (_ : Finite G) (wt : Block I → G), IsCertificate wt

end Lax696206.Certificate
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

-- Lax696206.Expansions
section
namespace Lax696206.Expansions

/-- The expansions `Exp(u)` of a word `u`: every gap of `u` is filled with a word of `F`. -/
def Exp {Ω : Type} (F : Language Ω) : List Ω → Language Ω
  | [] => F
  | ω :: u => {x | ∃ h ∈ F, ∃ x' ∈ Exp F u, x = h ++ ω :: x'}

end Lax696206.Expansions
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

-- Lax696206.GadgetTrees
section
namespace Lax696206.GadgetTrees

open Lax696206.Systems Lax696206.Trees Lax696206.DTDs Lax696206.LocalValidity
  Lax696206.Gadgets Lax696206.SystemDTD

variable {Y : Type} {I : System Y}

/-- A gadget tree: a locally valid tree whose root is labelled by a gadget. -/
def IsGadgetTree (τ : DTD (Label I)) (T : Tree (Label I)) : Prop :=
  LocallyValid τ T ∧ ∃ d : Gadget I, T.label = Label.gadget d

/-- A gadget forest: a forest of gadget trees. -/
def IsGadgetForest (τ : DTD (Label I)) (F : Forest (Label I)) : Prop :=
  ∀ T ∈ F, IsGadgetTree τ T

end Lax696206.GadgetTrees
end

-- Lax696206.ForestCodes
section
namespace Lax696206.ForestCodes

open Lax696206.Systems Lax696206.Tags Lax696206.Trees Lax696206.DTDs Lax696206.XmlEncoding
  Lax696206.SlotLabels Lax696206.Gadgets Lax696206.SixLists Lax696206.SystemDTD
  Lax696206.Blocks Lax696206.Spelling Lax696206.GadgetWords Lax696206.GadgetTrees

variable {Y : Type} {I : System Y}

mutual

/-- The code of the tree `d(z₁(F₁), …, zₘ(Fₘ))`: `[d z₁] h₁ [z̄₁ z₂] h₂ ⋯ hₘ [z̄ₘ d̄]`, where
`hₖ` is the code of the forest `Fₖ`. -/
def code : Tree (Label I) → List (Block I)
  | Tree.node (Label.gadget d) (Tree.node (Label.slot z) F :: Ts) =>
      Block.entry d z :: codeForest F ++ codeTail d z Ts
  | _ => []

/-- The part of the code of a tree with root label `d` after the code of the forest inside a
child labelled `z`, for the later children `Ts`. -/
def codeTail (d : Gadget I) (z : Slot Y) : Forest (Label I) → List (Block I)
  | [] => [Block.exit z d]
  | Tree.node (Label.slot z') F :: Ts => Block.sibling z z' :: codeForest F ++ codeTail d z' Ts
  | _ => []

/-- The code of a forest: the concatenation of the codes of its trees. -/
def codeForest : Forest (Label I) → List (Block I)
  | [] => []
  | T :: F => code T ++ codeForest F

end

/-- The set `𝓕` of the codes of gadget forests. -/
def codes (τ : DTD (Label I)) : Language (Block I) :=
  {h | ∃ F : Forest (Label I), IsGadgetForest τ F ∧ codeForest F = h}

end Lax696206.ForestCodes
end

-- Lax696206.Separator
section
namespace Lax696206.Separator

open Lax696206.Systems Lax696206.DTDs Lax696206.SystemDTD Lax696206.Blocks
  Lax696206.RootLists Lax696206.SiblingWords Lax696206.ForestCodes Lax696206.Expansions

variable {Y : Type} {I : System Y}

/-- A separator: a regular language of block words that contains every expansion of `β_W` and
no expansion of `β_P`. -/
def IsSeparator (τ : DTD (Label I)) (K : Language (Block I)) : Prop :=
  K.IsRegular ∧ (∀ u ∈ K, IsBlockWord I u) ∧
    Exp (codes τ) (β I (listW I)) ≤ K ∧ Exp (codes τ) (β I (listP I)) ⊓ K = ⊥

end Lax696206.Separator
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

-- Lax696206.Validators
section
namespace Lax696206.Validators

open Lax696206.Tags Lax696206.Trees Lax696206.XmlEncoding

variable {α : Type}

/-- A finite automaton `M` is a validator for a tree language `𝒯` if its language `L`
satisfies `L ∩ XML_Σ = xml(𝒯)`. -/
def IsValidator {Q : Type} [Fintype Q] (M : DFA (Tag α) Q) (𝒯 : Set (Tree α)) : Prop :=
  M.accepts ⊓ XMLS = xmlSet 𝒯

end Lax696206.Validators
end

-- Lax696206.XmlStreamability
section
namespace Lax696206.XmlStreamability
end Lax696206.XmlStreamability
end

-- Lax696206.StreamableDTDs
section
namespace Lax696206.StreamableDTDs

open Lax696206.Tags Lax696206.DTDs Lax696206.Documents Lax696206.XmlStreamability
  Lax696206.Validators

variable {α : Type}

/-- The validators of a DTD are the validators of the tree language of its documents. -/
def IsValidatorOfDTD {Q : Type} [Fintype Q] (M : DFA (Tag α) Q) (τ : DTD α) : Prop :=
  IsValidator M (Doc τ)

end Lax696206.StreamableDTDs
end

-- Lax696206.Values
section
namespace Lax696206.Values
end Lax696206.Values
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

-- Lax696206.ChainInTheRunningExample
section
namespace Lax696206.ChainInTheRunningExample

open Lax696206.RunningExample Lax696206.Tags Lax696206.DTDs Lax696206.StreamableDTDs
  Lax696206.SystemDTD Lax696206.Blocks Lax696206.Certificate Lax696206.Values
  Lax696206.Separator Lax696206.Wrap

/-- Every validator for the DTD of the running example yields a separator, and hence a
certificate. -/
axiom isSeparator_and_hasCertificate_of_isValidator (τ : DTD (Label system))
    (hτ : IsDTDOf system τ) {Q : Type} [Fintype Q] (M : DFA (Tag (Label system)) Q)
    (hM : IsValidatorOfDTD M τ) :
    IsSeparator τ {u | IsBlockWord system u ∧ wrap system u ∈ M.accepts} ∧
      HasCertificate system

end Lax696206.ChainInTheRunningExample
end
