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

end Lax633021.GraphClasses
end

-- Lax228581.TwinWidth
section
namespace Lax228581.TwinWidth
end Lax228581.TwinWidth
end

-- Lax434930.PolynomialTime
section
namespace Lax434930.PolynomialTime
end Lax434930.PolynomialTime
end

-- Lax434930.NondeterministicPolynomialTime
section
namespace Lax434930.NondeterministicPolynomialTime
end Lax434930.NondeterministicPolynomialTime
end

-- Lax956329.Instances
section
namespace Lax956329.Instances

open Lax228581.TwinWidth Lax434930.PolynomialTime Lax434930.NondeterministicPolynomialTime

structure Graph where
  n : ℕ
  graph : SimpleGraph (Fin n)

end Lax956329.Instances
end

-- Lax956329.LexicographicPower
section
namespace Lax956329.LexicographicPower

open Instances Lax434930.PolynomialTime

def product {V W : Type} (G : SimpleGraph V) (H : SimpleGraph W) : SimpleGraph (V × W) where
  Adj x y := G.Adj x.1 y.1 ∨ (x.1 = y.1 ∧ H.Adj x.2 y.2)
  symm := ⟨fun _ _ h => h.elim (fun a => Or.inl a.symm) (fun ⟨a, b⟩ => Or.inr ⟨a.symm, b.symm⟩)⟩
  loopless := ⟨fun x h => h.elim (G.loopless.irrefl x.1) (fun h => H.loopless.irrefl x.2 h.2)⟩

def Vertex (V : Type) : ℕ → Type
  | 0 => Unit
  | p + 1 => V × Vertex V p

def graph {V : Type} (G : SimpleGraph V) : (p : ℕ) → SimpleGraph (Vertex V p)
  | 0 => ⊥
  | p + 1 => product G (graph G p)

end Lax956329.LexicographicPower
end

-- Lax956329.Subdivision
section
namespace Lax956329.Subdivision

open Instances

abbrev Edge (K : Graph) := {p : Fin K.n × Fin K.n // p.1 < p.2 ∧ K.graph.Adj p.1 p.2}

abbrev Vertex (K : Graph) (l : ℕ) := Fin K.n ⊕ (Edge K × Fin (2 * l))

/-- Orient every old edge from its smaller endpoint to its larger one. -/
def forward (K : Graph) (l : ℕ) : Vertex K l → Vertex K l → Prop
  | .inl u, .inl v => l = 0 ∧ K.graph.Adj u v
  | .inl u, .inr (e, i) => u = e.val.1 ∧ i.val = 0
  | .inr (e, i), .inl v => v = e.val.2 ∧ i.val + 1 = 2 * l
  | .inr (e, i), .inr (f, j) => e = f ∧ i.val + 1 = j.val

def graph (K : Graph) (l : ℕ) : SimpleGraph (Vertex K l) := SimpleGraph.fromRel (forward K l)

end Lax956329.Subdivision
end

-- Lax633021.PowerClasses
section
namespace Lax633021.PowerClasses

open Lax956329 Lax956329.Instances Lax633021.GraphClasses

noncomputable def edgeCount (F : Graph) : ℕ := Nat.card (Subdivision.Edge F)

noncomputable def rounds (a : ℚ) (F : Graph) : ℕ :=
  ⌈Real.rpow (edgeCount F) a⌉₊

end Lax633021.PowerClasses
end

-- Lax633021.SubpowerClass
section
namespace Lax633021.SubpowerClass

open PowerClasses Lax633021.GraphClasses Lax228581.Treewidth Lax956329 Lax956329.Instances

def Subpolynomial (f : ℕ → ℝ) : Prop :=
  (∀ m, 0 < m → 1 ≤ f m) ∧
  ∀ ε : ℝ, 0 < ε → ∃ M : ℕ, ∀ m ≥ M, f m ≤ (m : ℝ) ^ ε

def family (f : ℕ → ℝ) : GraphClass :=
  fun _ => {G | ∀ n (J : SimpleGraph (Fin n)), Nonempty (J ↪g G) → 0 < J.edgeSet.ncard →
    ∃ D : TreeDecomposition J, ∀ i,
      ((D.bag i).card : ℝ) ≤ 4 * Real.sqrt J.edgeSet.ncard + J.edgeSet.ncard / f J.edgeSet.ncard}

axiom inclusion (f : ℕ → ℝ) (hf : Subpolynomial f)
    (a : ℚ) (ha : 0 < a) (ha' : a < 1) :
    ∃ R : ℕ, ∀ F : Graph, 0 < edgeCount F → R ≤ rounds a F →
      ∀ k : ℕ, 0 < k → ∀ n (G : SimpleGraph (Fin n)),
        Nonempty (G ↪g LexicographicPower.graph (Subdivision.graph F (rounds a F)) k) →
        G ∈ family f n

end Lax633021.SubpowerClass
end
