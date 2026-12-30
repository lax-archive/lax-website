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
namespace Lax183560.BranchDecompositions

inductive BinaryTree (α : Type) where
  | leaf : α → BinaryTree α
  | fork : BinaryTree α → BinaryTree α → BinaryTree α

/-- Leaves with multiplicity, in left-to-right order. -/
def BinaryTree.leaves {α : Type} : BinaryTree α → List α
  | .leaf a => [a]
  | .fork left right => left.leaves ++ right.leaves

/-- A valid branch tree contains each element of the ground set once. -/
def BinaryTree.Valid {α : Type} [DecidableEq α]
    (t : BinaryTree α) (ground : Finset α) : Prop :=
  t.leaves.Nodup ∧ t.leaves.toFinset = ground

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

abbrev Weight (n : ℕ) := Fin n → Fin n → ℕ

def between (w : Weight n) (A B : Side n) : ℕ := ∑ u ∈ A, ∑ v ∈ B, w u v

def load (w : Weight n) : Lax183560.BranchDecompositions.BinaryTree (Fin n) → ℕ
  | .leaf _ => 0
  | .fork l r => between w l.leaves.toFinset r.leaves.toFinset + max (load w l) (load w r)

def HasLoad (w : Weight n) (k : ℕ) : Prop :=
  ∃ T : Lax183560.BranchDecompositions.BinaryTree (Fin n), T.Valid Finset.univ ∧ load w T ≤ k

structure Multigraph where
  n : ℕ
  multiplicity : Weight n
  symmetric : ∀ i j, multiplicity i j = multiplicity j i
  loopless : ∀ i, multiplicity i i = 0

end Lax113256.Hierarchies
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

noncomputable def unitWeight (G : CubicGraph) : Weight G.n := by
  classical exact fun u v => if G.graph.Adj u v then 1 else 0

end Lax113256.WidthInstances
end

-- Lax113256.PortExpanders
section
namespace Lax113256.PortExpanders

open Lax641446.GapReduction Lax920634.EdgeExpansion

structure Gadget where
  n : ℕ
  graph : SimpleGraph (Fin n)

end Lax113256.PortExpanders
end

-- Lax113256.CubicWiring
section
namespace Lax113256.CubicWiring

open Lax641446.GapReduction Lax113256.Hierarchies Lax113256.WidthInstances Lax920634.EdgeExpansion

def incidence (M : Multigraph) (v : Fin M.n) := ∑ w, M.multiplicity v w

def request (M : Multigraph) := max (M.n^2) (Finset.univ.sup (incidence M))

structure Assembly (M : Multigraph) (c A : ℕ) where
  output : CubicGraph
  gadget : PortExpanders.Gadget
  number : (Fin M.n × Fin gadget.n) ≃ Fin output.n
  lower : M.n^2 ≤ gadget.n
  upper : gadget.n ≤ c * request M
  expands : ∀ T : Set (Fin gadget.n), min T.ncard Tᶜ.ncard ≤ A*(edgeBoundary gadget.graph T).ncard
  internal : ∀ i a b, gadget.graph.Adj a b → output.graph.Adj (number (i,a)) (number (i,b))
  external_matching : ∀ (p q r : Fin M.n × Fin gadget.n),
    output.graph.Adj (number p) (number q) → output.graph.Adj (number p) (number r) →
    p.1 ≠ q.1 → p.1 ≠ r.1 → q=r
  count : ∀ i j : Fin M.n, i ≠ j →
    ({p : Fin gadget.n × Fin gadget.n | output.graph.Adj (number (i,p.1)) (number (j,p.2))} : Set _).ncard =
      2*M.multiplicity i j

axiom lifted {M c A} (W : Assembly M c A) (size : 0 < M.n) :
    HasLoad M.multiplicity (40002*M.n^2) →
    HasLoad (unitWeight W.output) (40002*(2+2*c)*M.n^2)

end Lax113256.CubicWiring
end
