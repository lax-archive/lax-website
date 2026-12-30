-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Analysis.SpecialFunctions.Log.Base
import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Bipartite
import Mathlib.Combinatorics.SimpleGraph.Finite
import Mathlib.Combinatorics.SimpleGraph.Maps
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Lattice.Fold
import Mathlib.Data.Finset.Max
import Mathlib.Data.Finset.Prod
import Mathlib.Data.Fintype.EquivFin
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

-- Lax183560.BranchDecompositions
section
namespace Lax183560
end Lax183560

namespace Lax183560.BranchDecompositions
end Lax183560.BranchDecompositions
end

-- Lax641446.GapReduction
section
namespace Lax641446.GapReduction
end Lax641446.GapReduction
end

-- Lax113256.Hierarchies
section
namespace Lax113256.Hierarchies

open Lax183560.BranchDecompositions Lax641446.GapReduction

variable {n : ℕ}

abbrev Side (n : ℕ) := Finset (Fin n)

end Lax113256.Hierarchies
end

-- Lax183560.AncestorForest
section
namespace Lax183560
end Lax183560
end

-- Lax920634.EdgeExpansion
section
namespace Lax920634.EdgeExpansion

/-- Boundary edges oriented from the set to its complement, each counted once. -/
def edgeBoundary {V : Type} (G : SimpleGraph V) (S : Set V) : Set (V × V) :=
  {e | e.1 ∈ S ∧ e.2 ∉ S ∧ G.Adj e.1 e.2}

end Lax920634.EdgeExpansion
end

-- Lax113256.WidthInstances
section
namespace Lax113256.WidthInstances

open Lax113256.Hierarchies Lax641446.GapReduction

structure CubicGraph where
  n : ℕ
  graph : SimpleGraph (Fin n)
  cubic : ∀ v, (graph.neighborSet v).ncard = 3
  bipartite : graph.IsBipartite

noncomputable def cut (G : CubicGraph) (S : Side G.n) : ℕ :=
  (Lax920634.EdgeExpansion.edgeBoundary G.graph (S : Set (Fin G.n))).ncard

def Order {n : ℕ} (l : List (Fin n)) : Prop := l.Perm (List.finRange n)

end Lax113256.WidthInstances
end

-- Lax183560.CutRank
section
namespace Lax183560
end Lax183560
end

-- Lax271696.CliqueExpr
section
namespace Lax271696.CliqueExpr
end Lax271696.CliqueExpr
end

-- Lax113256.LayoutParameters
section
namespace Lax113256.LayoutParameters

open Lax113256.WidthInstances Lax113256.Hierarchies

open Lax183560 Lax271696.CliqueExpr

noncomputable section

def arrangement (G : CubicGraph) : ℕ := sInf {k | ∃ l : List (Fin G.n), Order l ∧
  (∑ i ∈ Finset.range G.n, cut G (l.take i).toFinset) ≤ k}

end

end Lax113256.LayoutParameters
end
