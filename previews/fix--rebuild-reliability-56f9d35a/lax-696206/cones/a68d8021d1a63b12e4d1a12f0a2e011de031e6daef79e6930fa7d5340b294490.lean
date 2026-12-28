-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Group.Defs
import Mathlib.Computability.DFA
import Mathlib.Computability.Language
import Mathlib.Data.Finite.Defs
import Mathlib.Data.List.Chain
import Mathlib.Data.List.Infix
import Mathlib.Data.Set.Basic
import Mathlib.Data.Set.Defs
import Mathlib.Data.Set.Function

-- Lax696206.Systems
section
namespace Lax696206.Systems
end Lax696206.Systems
end

-- Lax696206.Blocks
section
namespace Lax696206.Blocks
end Lax696206.Blocks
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

-- Lax696206.SystemDTD
section
namespace Lax696206.SystemDTD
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

-- Lax696206.Certificate
section
namespace Lax696206.Certificate
end Lax696206.Certificate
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

-- Lax696206.Separator
section
namespace Lax696206.Separator
end Lax696206.Separator
end

-- Lax696206.Solutions
section
namespace Lax696206.Solutions
end Lax696206.Solutions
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

-- Lax696206.WeightSeparator
section
namespace Lax696206.WeightSeparator
end Lax696206.WeightSeparator
end

-- Lax696206.Wrap
section
namespace Lax696206.Wrap
end Lax696206.Wrap
end

-- Lax696206.ChangesOfThePromise
section
namespace Lax696206.ChangesOfThePromise

open Lax696206.Systems Lax696206.Solutions Lax696206.Tags Lax696206.Trees
  Lax696206.XmlEncoding Lax696206.DTDs Lax696206.Documents Lax696206.StreamableDTDs
  Lax696206.SystemDTD Lax696206.Blocks Lax696206.Certificate Lax696206.Separator
  Lax696206.Wrap Lax696206.WeightSeparator

variable {α : Type} {Y : Type}

/-- A validator for `τ` under the promise that the input encodes a single tree with the root
label of `τ`. -/
def IsValidatorOnRootTrees {Q : Type} [Fintype Q] (M : DFA (Tag α) Q) (τ : DTD α) : Prop :=
  M.accepts ⊓ xmlSet {T : Tree α | T.label = τ.root} = xmlSet (Doc τ)

/-- A validator answers correctly on the trees with the root label in particular. -/
axiom isValidatorOnRootTrees_of_isValidator [Finite α] (τ : DTD α) {Q : Type} [Fintype Q]
    (M : DFA (Tag α) Q) (hM : IsValidatorOfDTD M τ) :
    IsValidatorOnRootTrees M τ

end Lax696206.ChangesOfThePromise
end
