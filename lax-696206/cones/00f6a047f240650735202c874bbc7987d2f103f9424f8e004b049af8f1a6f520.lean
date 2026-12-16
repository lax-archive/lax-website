-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Group.Defs
import Mathlib.Algebra.GroupWithZero.Units.Fintype
import Mathlib.Computability.DFA
import Mathlib.Computability.Language
import Mathlib.Data.Finite.Defs
import Mathlib.Data.Finset.Card
import Mathlib.Data.List.Chain
import Mathlib.Data.List.Infix
import Mathlib.Data.Set.Basic
import Mathlib.Data.Set.Defs
import Mathlib.Data.Set.Function
import Mathlib.GroupTheory.OrderOfElement
import Mathlib.SetTheory.Cardinal.Finite

-- Lax696206.CompletedActions
section
namespace Lax696206.CompletedActions

variable {Ω Q : Type}

/-- The completed action of a letter `ω`: `s · η(ω) = (s · ω) · f_{s · ω}`. -/
def η (M : DFA Ω Q) (f : Q → List Ω) (ω : Ω) (s : Q) : Q :=
  M.evalFrom (M.step s ω) (f (M.step s ω))

/-- The completed action of a word: the completed actions of its letters, where a product of
maps applies its left factor first. -/
def ηWord (M : DFA Ω Q) (f : Q → List Ω) (u : List Ω) (s : Q) : Q :=
  u.foldl (fun s' ω => η M f ω s') s

end Lax696206.CompletedActions
end

-- Lax696206.HomeStates
section
namespace Lax696206.HomeStates
end Lax696206.HomeStates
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

end Lax696206.RunningDocuments
end

-- Lax696206.Wrap
section
namespace Lax696206.Wrap
end Lax696206.Wrap
end

-- Lax696206.RunningBodies
section
namespace Lax696206.RunningBodies

open Lax696206.RunningExample Lax696206.XmlEncoding Lax696206.SlotLabels Lax696206.RootLists
  Lax696206.Blocks Lax696206.SiblingWords Lax696206.GadgetWords Lax696206.ForestCodes
  Lax696206.Wrap Lax696206.RunningDocuments

open Port Slot

/-- The block word `h_A = γ_{d, A L_x}`. -/
def hA : List (Block system) :=
  γ d [port A, L Var.x]

end Lax696206.RunningBodies
end

-- Lax696206.Weights
section
namespace Lax696206.Weights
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

-- Lax696206.Separator
section
namespace Lax696206.Separator
end Lax696206.Separator
end

-- Lax696206.StateCompletions
section
namespace Lax696206.StateCompletions
end Lax696206.StateCompletions
end

-- Lax696206.WeightSeparator
section
namespace Lax696206.WeightSeparator
end Lax696206.WeightSeparator
end

-- Lax696206.SeparatorThatCounts
section
namespace Lax696206.SeparatorThatCounts

open Lax696206.RunningExample Lax696206.DTDs Lax696206.RootLists Lax696206.SystemDTD
  Lax696206.Blocks Lax696206.SiblingWords Lax696206.ForestCodes Lax696206.Separator
  Lax696206.WeightSeparator Lax696206.HomeStates Lax696206.StateCompletions
  Lax696206.CompletedActions Lax696206.RunningBodies Lax696206.RunningWeights

/-- The parity of the number of blocks read. -/
inductive Parity : Type where
  /-- An even number of blocks. -/
  | even : Parity
  /-- An odd number of blocks. -/
  | odd : Parity
  deriving DecidableEq

/-- The other parity. -/
def Parity.flip : Parity → Parity
  | Parity.even => Parity.odd
  | Parity.odd => Parity.even

/-- The automaton that also records the parity of the number of blocks read: it starts in
`(1, even)` and accepts by the running product alone. -/
def countingAutomaton : DFA (Block system) (ℤˣ × Parity) where
  step s ω := (s.1 * wt ω, s.2.flip)
  start := (1, Parity.even)
  accept := {s | s.1 = -1}

/-- The two even states. -/
def evenStates : Finset (ℤˣ × Parity) :=
  {(1, Parity.even), (-1, Parity.even)}

/-- The completions: `h_A` for the odd states and the empty word for the even ones. -/
def completion : ℤˣ × Parity → List (Block system)
  | (_, Parity.odd) => hA
  | (_, Parity.even) => []

/-- The completed codes of gadget forests act as the identity (on the two even states). -/
axiom ηWord_code (τ : DTD (Label system)) (hτ : IsDTDOf system τ) (h : List (Block system))
    (hh : h ∈ codes τ) (s : ℤˣ × Parity) (hs : s ∈ evenStates) :
    ηWord countingAutomaton completion h s = s

end Lax696206.SeparatorThatCounts
end
