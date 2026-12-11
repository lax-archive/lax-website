-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Finite
import Mathlib.Data.Finset.Lattice.Fold
import Mathlib.Data.Finset.Prod
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.List.Basic
import Mathlib.Data.List.OfFn
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card
import Mathlib.Data.ZMod.Basic
import Mathlib.LinearAlgebra.Matrix.Rank
import Mathlib.Order.Lattice.Nat
import Mathlib.Tactic.DeriveFintype

-- Lax183560.BranchDecompositions
section
namespace Lax183560
end Lax183560
end

-- Lax228581.TwinWidth
section
namespace Lax228581.TwinWidth
end Lax228581.TwinWidth
end

-- Lax759944.RamPolytime
section
namespace Lax759944.RamPolytime
end Lax759944.RamPolytime
end

-- Lax528502.AuxiliaryTree
section
namespace Lax528502.AuxiliaryTree

open Lax183560 Lax228581.TwinWidth Lax759944.RamPolytime

inductive Tree (V : Type)
  | leaf (v : V)
  | two (a b : Tree V)
  | three (a b c : Tree V)
  | four (a b c d : Tree V)
  | five (a b c d e : Tree V)

variable {V : Type}

/-- A predicate holds below every node, including the root. -/
def Tree.All (P : Tree V → Prop) : Tree V → Prop
  | h@(.leaf _) => P h
  | h@(.two a b) => P h ∧ a.All P ∧ b.All P
  | h@(.three a b c) => P h ∧ a.All P ∧ b.All P ∧ c.All P
  | h@(.four a b c d) => P h ∧ a.All P ∧ b.All P ∧ c.All P ∧ d.All P
  | h@(.five a b c d e) => P h ∧ a.All P ∧ b.All P ∧ c.All P ∧ d.All P ∧ e.All P

end Lax528502.AuxiliaryTree
end
