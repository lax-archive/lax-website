-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Computability.DFA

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

-- Lax696206.ChainDocuments
section
namespace Lax696206.ChainDocuments

open Lax696206.Trees Lax696206.DTDs Lax696206.Documents

/-- The alphabet `Σ = {r, a}`. -/
inductive Label : Type where
  /-- The root label `r`. -/
  | r : Label
  /-- The label `a`. -/
  | a : Label

/-- The DTD `τ` has the root label `r` and the rules `r → a | ε` and `a → a | ε`. -/
def HasChainRules (τ : DTD Label) : Prop :=
  τ.root = Label.r ∧ τ.content Label.r = {[Label.a], []} ∧
    τ.content Label.a = {[Label.a], []}

/-- The path of `n` nodes labelled `a`, as a forest; it is empty for `n = 0`. -/
def path : ℕ → Forest Label
  | 0 => []
  | n + 1 => [Tree.node Label.a (path n)]

/-- The tree with the root `r` above a path of `n` nodes labelled `a`. -/
def chain (n : ℕ) : Tree Label :=
  Tree.node Label.r (path n)

/-- The documents of the DTD are the chains. -/
axiom doc_eq (τ : DTD Label) (hτ : HasChainRules τ) :
    Doc τ = {T | ∃ n : ℕ, T = chain n}

end Lax696206.ChainDocuments
end
