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

end Lax696206.Trees
end

-- Lax696206.DTDs
section
namespace Lax696206.DTDs
end Lax696206.DTDs
end

-- Lax696206.Documents
section
namespace Lax696206.Documents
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

/-- The path of `n` nodes labelled `a`, as a forest; it is empty for `n = 0`. -/
def path : ℕ → Forest Label
  | 0 => []
  | n + 1 => [Tree.node Label.a (path n)]

/-- The tree with the root `r` above a path of `n` nodes labelled `a`. -/
def chain (n : ℕ) : Tree Label :=
  Tree.node Label.r (path n)

end Lax696206.ChainDocuments
end
