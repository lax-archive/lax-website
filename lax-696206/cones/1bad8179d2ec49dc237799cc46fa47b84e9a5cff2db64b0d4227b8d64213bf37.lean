-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Computability.DFA
import Mathlib.Computability.Language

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
