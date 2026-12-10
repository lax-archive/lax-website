-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.MvPolynomial.Basic
import Mathlib.Algebra.MvPolynomial.Rename
import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card
import Mathlib.GroupTheory.Perm.Basic
import Mathlib.Logic.Function.Iterate
import Mathlib.Logic.Relation
import Mathlib.Order.Lattice.Nat

-- Lax461425.Circuits
section
namespace Lax461425.Circuits.Circuit.ComputesAt
end Lax461425.Circuits.Circuit.ComputesAt

namespace Lax461425.Circuits

/-- The label of a gate: a variable, a constant, or one of the operations `+` and `×`. -/
inductive GateLabel (V K : Type*) where
  | var (x : V)
  | const (c : K)
  | add
  | mul

namespace GateLabel

variable {V K : Type*}

/-- Input gates are the gates labelled by a variable or a constant. -/
def IsInput : GateLabel V K → Prop
  | var _ => True
  | const _ => True
  | add => False
  | mul => False

end GateLabel

/-- An algebraic circuit with variables `V` and constants from `K`. -/
structure Circuit (V K : Type*) where
  /-- The finite set of gates. -/
  Gate : Type
  [fintypeGate : Fintype Gate]
  /-- The label of each gate. -/
  label : Gate → GateLabel V K
  /-- `wire g h` is the multiplicity of the wire from `h` into `g`. -/
  wire : Gate → Gate → ℕ
  /-- The output gate. -/
  out : Gate
  /-- Input gates have no children. -/
  wire_eq_zero_of_isInput : ∀ g h, (label g).IsInput → wire g h = 0
  /-- There is no directed cycle. -/
  acyclic : ∀ g, ¬ Relation.TransGen (fun h g => 0 < wire g h) g g
  /-- Every gate lies on a path to the output gate. -/
  reaches_out : ∀ g, Relation.ReflTransGen (fun h g => 0 < wire g h) g out

attribute [instance] Circuit.fintypeGate

namespace Circuit

variable {V K : Type*} (C : Circuit V K)

end Circuit

end Lax461425.Circuits
end

-- Lax461425.MatrixSymmetry
section
namespace Lax461425.MatrixSymmetry
end Lax461425.MatrixSymmetry
end

-- Lax461425.SymmetricFamilies
section
namespace Lax461425.SymmetricFamilies

open MatrixSymmetry

/-- Polynomials in the variables of an `n × n` matrix. -/
abbrev MatrixPolynomial (n : ℕ) (K : Type*) [CommSemiring K] :=
  MvPolynomial (Fin n × Fin n) K

end Lax461425.SymmetricFamilies
end

-- Lax461425.HomomorphismPolynomials
section
open Lax461425.SymmetricFamilies (MatrixPolynomial)

namespace Lax461425.HomomorphismPolynomials

/-- A finite bipartite multigraph with bipartition `A ⊎ B`. -/
structure Pattern where
  /-- The left side of the bipartition. -/
  A : Type
  /-- The right side of the bipartition. -/
  B : Type
  [fintypeA : Fintype A]
  [decEqA : DecidableEq A]
  [fintypeB : Fintype B]
  [decEqB : DecidableEq B]
  /-- `mult a b` is the number of edges between `a` and `b`. -/
  mult : A → B → ℕ

attribute [instance] Pattern.fintypeA Pattern.decEqA Pattern.fintypeB Pattern.decEqB

/-- The underlying simple graph of a pattern: `a` and `b` are adjacent if `F.mult a b ≠ 0`. -/
def underlying (F : Pattern) : SimpleGraph (F.A ⊕ F.B) :=
  SimpleGraph.fromRel fun u v => ∃ a b, u = Sum.inl a ∧ v = Sum.inr b ∧ F.mult a b ≠ 0

end Lax461425.HomomorphismPolynomials
end

-- Lax461425.Forestwidth
section
namespace Lax461425.Forestwidth

open HomomorphismPolynomials

/-- A tree decomposition of the pattern `F` whose tree has depth at most `Δ` and an empty root
bag, and whose bags have at most `k` elements. -/
structure DepthDecomposition (F : Pattern) (Δ k : ℕ) where
  /-- The nodes of the tree. -/
  Node : Type
  [fintypeNode : Fintype Node]
  /-- The root of the tree. -/
  root : Node
  /-- The parent of each node; the root is its own parent. -/
  parent : Node → Node
  parent_root : parent root = root
  /-- Every node is at distance at most `Δ` from the root. -/
  depth_le : ∀ t, parent^[Δ] t = root
  /-- The bag of each node. -/
  bag : Node → Finset (F.A ⊕ F.B)
  bag_root : bag root = ∅
  card_bag_le : ∀ t, (bag t).card ≤ k
  /-- Every vertex lies in some bag. -/
  exists_mem_bag : ∀ v, ∃ t, v ∈ bag t
  /-- Both endpoints of every edge lie in a common bag. -/
  exists_edge_mem_bag : ∀ a b, F.mult a b ≠ 0 → ∃ t, Sum.inl a ∈ bag t ∧ Sum.inr b ∈ bag t
  /-- The nodes whose bags contain a vertex `v` induce a connected subtree: at most one of
  them has a parent whose bag does not contain `v`. -/
  connected : ∀ v t t', v ∈ bag t → v ∉ bag (parent t) → v ∈ bag t' → v ∉ bag (parent t') →
    t = t'

attribute [instance] DepthDecomposition.fintypeNode

/-- `fw_Δ(F) ≤ w`: the pattern `F` has a tree decomposition of depth at most `Δ` with empty
root bag and bags of size at most `w + 1`. -/
def ForestwidthLE (Δ w : ℕ) (F : Pattern) : Prop :=
  Nonempty (DepthDecomposition F Δ (w + 1))

end Lax461425.Forestwidth
end

-- Lax183560.PathDecomposition
section
namespace Lax183560
end Lax183560

namespace Lax183560.PathDecomposition
end Lax183560.PathDecomposition

namespace Lax183560.PathDecomposition.PathDecomposition
end Lax183560.PathDecomposition.PathDecomposition
end

-- Lax183560.Pathwidth
section
namespace Lax183560.Pathwidth
end Lax183560.Pathwidth
end

-- Lax183560.AncestorForest
section
namespace Lax183560
end Lax183560

namespace Lax183560.AncestorForest
end Lax183560.AncestorForest

namespace Lax183560.AncestorForest.AncestorForest
end Lax183560.AncestorForest.AncestorForest
end

-- Lax183560.TreeDepth
section
namespace Lax183560.TreeDepth
end Lax183560.TreeDepth
end

-- Lax228581.Treewidth
section
namespace Lax228581.Treewidth

/-- A tree decomposition of a simple graph: a finite tree of nodes with a bag
of graph vertices at each node, such that the bags cover every vertex and
every edge, and the nodes whose bags contain any fixed vertex induce a
connected subgraph of the tree. -/
structure TreeDecomposition {V : Type} (G : SimpleGraph V) where
  /-- The node type of the decomposition tree. -/
  Node : Type
  /-- The decomposition tree is finite. -/
  [nodeFintype : Fintype Node]
  /-- The graph on the decomposition nodes. -/
  tree : SimpleGraph Node
  /-- The node graph is a tree. -/
  isTree : tree.IsTree
  /-- The bag assigned to each decomposition node. -/
  bag : Node → Finset V
  /-- Every graph vertex appears in at least one bag. -/
  vertex_mem_bag : ∀ v : V, ∃ i : Node, v ∈ bag i
  /-- Every graph edge has both endpoints together in at least one bag. -/
  edge_mem_bag : ∀ ⦃u v : V⦄, G.Adj u v → ∃ i : Node, u ∈ bag i ∧ v ∈ bag i
  /-- For each graph vertex, the nodes whose bags contain it induce a
  connected subgraph of the tree. -/
  bag_indices_connected :
    ∀ v : V, (tree.induce {i : Node | v ∈ bag i}).Connected

/-- `G` has a tree decomposition all of whose bags have at most `w + 1`
vertices. -/
def HasTreewidthAtMost {V : Type} (G : SimpleGraph V) (w : ℕ) : Prop :=
  ∃ D : TreeDecomposition G, ∀ i, (D.bag i).card ≤ w + 1

end Lax228581.Treewidth
end

-- Lax461425.PatternWidths
section
namespace Lax461425.PatternWidths

open HomomorphismPolynomials

/-- The pattern has treewidth at most `k`: its underlying simple graph has a tree decomposition
with bags of size at most `k + 1`. -/
def TreewidthLE (k : ℕ) (F : Pattern) : Prop :=
  Lax228581.Treewidth.HasTreewidthAtMost (underlying F) k

end Lax461425.PatternWidths
end

-- Lax461425.TreewidthForestwidth
section
namespace Lax461425.TreewidthForestwidth

open HomomorphismPolynomials Forestwidth PatternWidths

/-- Every tree decomposition can be rooted below a new node with an empty bag. -/
axiom exists_forestwidthLE_of_treewidthLE {w : ℕ} {F : Pattern} (h : TreewidthLE w F) :
    ∃ Δ, 1 ≤ Δ ∧ ForestwidthLE Δ w F

end Lax461425.TreewidthForestwidth
end
