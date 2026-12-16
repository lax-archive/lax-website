-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d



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

/-- `Subtree S T`: the tree `S` is the subtree of `T` rooted at some node of `T`. -/
inductive Subtree : Tree α → Tree α → Prop
  /-- The subtree rooted at the root is the tree itself. -/
  | root (T : Tree α) : Subtree T T
  /-- A subtree of a child `T` of the root of `a(F)` is a subtree of `a(F)`. -/
  | child {S T : Tree α} {a : α} {F : Forest α} (hT : T ∈ F) (hS : Subtree S T) :
      Subtree S (Tree.node a F)

end Lax696206.Trees
end
