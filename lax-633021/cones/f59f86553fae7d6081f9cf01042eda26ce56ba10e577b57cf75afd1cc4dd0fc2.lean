-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Real.Sqrt
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Connectivity.Connected
import Mathlib.Combinatorics.SimpleGraph.Maps
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card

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

end Lax228581.Treewidth
end

-- Lax633021.GraphClasses
section
namespace Lax633021.GraphClasses

/-- A class of finite simple graphs, represented on numbered vertex sets. -/
abbrev GraphClass := (n : ℕ) → Set (SimpleGraph (Fin n))

/-- Every graph that embeds as an induced subgraph of a member also belongs. -/
def IsHereditary (C : GraphClass) : Prop :=
  ∀ (m n : ℕ) (H : SimpleGraph (Fin m)) (G : SimpleGraph (Fin n)),
    G ∈ C n → Nonempty (H ↪g G) → H ∈ C m

end Lax633021.GraphClasses
end

-- Lax956329.Instances
section
namespace Lax956329
end Lax956329

namespace Lax956329.Instances
end Lax956329.Instances
end

-- Lax633021.PowerClasses
section
namespace Lax633021.PowerClasses
end Lax633021.PowerClasses
end

-- Lax633021.SubpowerClass
section
namespace Lax633021.SubpowerClass

open PowerClasses Lax633021.GraphClasses Lax228581.Treewidth Lax956329 Lax956329.Instances

def Subpolynomial (f : ℕ → ℝ) : Prop :=
  (∀ m, 0 < m → 1 ≤ f m) ∧
  ∀ ε : ℝ, 0 < ε → ∃ M : ℕ, ∀ m ≥ M, f m ≤ (m : ℝ) ^ ε

def DivisorBound (C : GraphClass) (f : ℕ → ℝ) : Prop :=
  ∃ c : ℝ, 0 < c ∧ ∀ n (G : SimpleGraph (Fin n)), G ∈ C n → 0 < G.edgeSet.ncard →
    ∃ D : TreeDecomposition G, ∀ i,
      ((D.bag i).card : ℝ) ≤ c * (G.edgeSet.ncard / f G.edgeSet.ncard)

def family (f : ℕ → ℝ) : GraphClass :=
  fun _ => {G | ∀ n (J : SimpleGraph (Fin n)), Nonempty (J ↪g G) → 0 < J.edgeSet.ncard →
    ∃ D : TreeDecomposition J, ∀ i,
      ((D.bag i).card : ℝ) ≤ 4 * Real.sqrt J.edgeSet.ncard + J.edgeSet.ncard / f J.edgeSet.ncard}

axiom structure_bound (f : ℕ → ℝ) (hf : Subpolynomial f) :
    IsHereditary (family f) ∧ DivisorBound (family f) f

end Lax633021.SubpowerClass
end
