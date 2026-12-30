-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Bipartite
import Mathlib.Combinatorics.SimpleGraph.Finite
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Max
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.List.OfFn
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Rat.Defs
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Card
import Mathlib.Data.ZMod.Basic
import Mathlib.LinearAlgebra.Matrix.Rank
import Mathlib.Order.Lattice.Nat
import Mathlib.Tactic.Positivity

-- Lax641446.GapReduction
section
namespace Lax641446.GapReduction
end Lax641446.GapReduction
end

-- Lax920634.EdgeExpansion
section
namespace Lax920634.EdgeExpansion
end Lax920634.EdgeExpansion
end

-- Lax113256.PortExpanders
section
namespace Lax113256.PortExpanders

open Lax641446.GapReduction Lax920634.EdgeExpansion

structure Gadget where
  n : ℕ
  graph : SimpleGraph (Fin n)

def ports (F : Gadget) : Set (Fin F.n) := {v | (F.graph.neighborSet v).ncard = 2}

end Lax113256.PortExpanders
end
