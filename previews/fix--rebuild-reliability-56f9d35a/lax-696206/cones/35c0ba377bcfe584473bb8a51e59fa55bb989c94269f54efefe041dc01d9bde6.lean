-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Computability.DFA
import Mathlib.Computability.Halting
import Mathlib.Computability.Language
import Mathlib.Computability.Primrec.List
import Mathlib.Order.Fin.Basic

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

open Lax696206.DTDs

/-- A coded finite automaton: a transition table and a list of accepting states. -/
structure AutomatonCode where
  /-- The transition table: row `q` lists the states `q · 0, q · 1, …`. -/
  table : List (List ℕ)
  /-- The accepting states. -/
  accepting : List ℕ

/-- A coded automaton is the pair of its two lists. -/
def automatonCodeEquiv : AutomatonCode ≃ List (List ℕ) × List ℕ where
  toFun c := (c.table, c.accepting)
  invFun x := ⟨x.1, x.2⟩
  left_inv := fun _ => rfl
  right_inv := fun _ => rfl

instance : Primcodable AutomatonCode := Primcodable.ofEquiv _ automatonCodeEquiv

/-- The automaton over the letters `0, …, n - 1` described by a code. With `k` rows in the
table, its states are `0, …, k`. The entry for the state `q` and the letter `a`, or `k` if it
is missing, is cut off at `k` (`Fin.clamp x k` is the minimum of `x` and `k`). -/
def AutomatonCode.toDFA (c : AutomatonCode) (n : ℕ) : DFA (Fin n) (Fin (c.table.length + 1)) where
  step q a := Fin.clamp ((c.table.getD q []).getD a c.table.length) c.table.length
  start := 0
  accept := {q | (q : ℕ) ∈ c.accepting}

/-- A coded DTD over the labels `0, …, m`, with root label `0`. -/
structure DTDCode where
  /-- A coded automaton for the content model of the root label `0`. -/
  rootRule : AutomatonCode
  /-- Coded automata for the content models of the labels `1, …, m`. -/
  rules : List AutomatonCode

/-- A coded DTD is the pair of its root rule and the list of its other rules. -/
def dtdCodeEquiv : DTDCode ≃ AutomatonCode × List AutomatonCode where
  toFun c := (c.rootRule, c.rules)
  invFun x := ⟨x.1, x.2⟩
  left_inv := fun _ => rfl
  right_inv := fun _ => rfl

instance : Primcodable DTDCode := Primcodable.ofEquiv _ dtdCodeEquiv

/-- The DTD described by a code: its labels are `0, …, m`, its root label is `0`, and the
content model of a label is the language of its coded automaton. -/
def DTDCode.toDTD (c : DTDCode) : DTD (Fin (c.rules.length + 1)) where
  root := 0
  content a := (((c.rootRule :: c.rules).get a).toDFA (c.rules.length + 1)).accepts
  regular _ := ⟨_, inferInstance, _, rfl⟩

end Lax696206.StreamabilityProblem
end

-- Lax696206.MainTheorem
section
namespace Lax696206.MainTheorem

open Lax696206.StreamableDTDs Lax696206.StreamabilityProblem

/-- No algorithm decides whether a given DTD is XML-streamable. -/
axiom not_computablePred_xmlStreamableDTD :
    ¬ ComputablePred fun c : DTDCode => XmlStreamableDTD c.toDTD

end Lax696206.MainTheorem
end
