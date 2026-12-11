-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Maps
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Nat.Log
import Mathlib.Order.SetNotation
import Mathlib.SetTheory.Cardinal.Finite
import Mathlib.SetTheory.Cardinal.NatCard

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

-- Lax871432.GraphClasses
section
namespace Lax871432.GraphClasses

/-- A class of finite simple graphs, given by an isomorphism-invariant predicate on the
finite simple graphs. -/
structure GraphClass where
  /-- The graphs of the class. -/
  Mem : ∀ {V : Type} [Finite V], SimpleGraph V → Prop
  /-- The class is invariant under isomorphism. -/
  mem_congr : ∀ {V W : Type} [Finite V] [Finite W] {F : SimpleGraph V} {F' : SimpleGraph W},
    Nonempty (F ≃g F') → (Mem F ↔ Mem F')

end Lax871432.GraphClasses
end

-- Lax119563.TreewidthClasses
section
open Lax228581.Treewidth Lax871432.GraphClasses

namespace Lax119563.TreewidthClasses

/-- An isomorphism `e : F ≃g F'` carries a tree decomposition of `F` to one of `F'` with the
same tree and the images of the bags. -/
private def mapTreeDecomposition {V W : Type} {F : SimpleGraph V} {F' : SimpleGraph W} (e : F ≃g F')
    (D : TreeDecomposition F) : TreeDecomposition F' where
  Node := D.Node
  nodeFintype := D.nodeFintype
  tree := D.tree
  isTree := D.isTree
  bag i := (D.bag i).map e.toEquiv.toEmbedding
  vertex_mem_bag v := by
    obtain ⟨i, hi⟩ := D.vertex_mem_bag (e.symm v)
    exact ⟨i, Finset.mem_map.2 ⟨e.symm v, hi, by simp⟩⟩
  edge_mem_bag u v huv := by
    obtain ⟨i, hu, hv⟩ := D.edge_mem_bag (e.symm.map_adj_iff.2 huv)
    exact ⟨i, Finset.mem_map.2 ⟨e.symm u, hu, by simp⟩, Finset.mem_map.2 ⟨e.symm v, hv, by simp⟩⟩
  bag_indices_connected v := by
    have h : {i | v ∈ (D.bag i).map e.toEquiv.toEmbedding} = {i | e.symm v ∈ D.bag i} := by
      ext i
      simp only [Set.mem_ofPred_eq, Finset.mem_map_equiv]
      rfl
    rw [h]
    exact D.bag_indices_connected (e.symm v)

private theorem hasTreewidthAtMost_congr {V W : Type} {F : SimpleGraph V} {F' : SimpleGraph W}
    (e : F ≃g F') (w : ℕ) : HasTreewidthAtMost F w → HasTreewidthAtMost F' w := by
  rintro ⟨D, hD⟩
  exact ⟨mapTreeDecomposition e D, fun i => by
    simpa [mapTreeDecomposition] using hD i⟩

/-- The class `𝒯_k` of finite simple graphs of treewidth at most `k`. -/
def treewidthClass (k : ℕ) : GraphClass where
  Mem F := HasTreewidthAtMost F k
  mem_congr := by
    rintro V W _ _ F F' ⟨e⟩
    exact ⟨hasTreewidthAtMost_congr e k, hasTreewidthAtMost_congr e.symm k⟩

end Lax119563.TreewidthClasses
end

-- Lax871432.HomomorphismCounts
section
namespace Lax871432.HomomorphismCounts

/-- $\hom(F, G)$, the number of homomorphisms from `F` to `G`. -/
noncomputable def homCount {V W : Type*} (F : SimpleGraph V) (G : SimpleGraph W) : ℕ :=
  Nat.card (F →g G)

end Lax871432.HomomorphismCounts
end

-- Lax871432.IsomorphismRelaxations
section
namespace Lax871432.IsomorphismRelaxations

/-- A *graph isomorphism relaxation*: an equivalence relation on finite simple graphs which
relates any two isomorphic graphs, and is therefore invariant under isomorphism. -/
structure GraphIsoRelaxation where
  /-- The relation itself. -/
  Rel : ∀ ⦃V W : Type⦄ [Finite V] [Finite W], SimpleGraph V → SimpleGraph W → Prop
  /-- Isomorphic graphs are related; in particular the relation is reflexive. -/
  rel_of_iso : ∀ {V W : Type} [Finite V] [Finite W] {G : SimpleGraph V} {H : SimpleGraph W},
    Nonempty (G ≃g H) → Rel G H
  /-- The relation is symmetric. -/
  symm : ∀ {V W : Type} [Finite V] [Finite W] {G : SimpleGraph V} {H : SimpleGraph W},
    Rel G H → Rel H G
  /-- The relation is transitive. -/
  trans : ∀ {U V W : Type} [Finite U] [Finite V] [Finite W] {G : SimpleGraph U}
    {H : SimpleGraph V} {K : SimpleGraph W}, Rel G H → Rel H K → Rel G K

end Lax871432.IsomorphismRelaxations
end

-- Lax871432.HomomorphismIndistinguishability
section
open Lax871432.GraphClasses Lax871432.HomomorphismCounts Lax871432.IsomorphismRelaxations

namespace Lax871432.HomomorphismIndistinguishability

/-- *Homomorphism indistinguishability over `𝓕`*: the graph isomorphism relaxation relating
two graphs when they receive the same number of homomorphisms from every graph of `𝓕`. -/
def homIndRel (𝓕 : GraphClass) : GraphIsoRelaxation where
  Rel := @fun _ _ _ _ G H =>
    ∀ ⦃m : ℕ⦄ (F : SimpleGraph (Fin m)), 𝓕.Mem F → homCount F G = homCount F H
  rel_of_iso := by
    -- Postcomposing with the isomorphism is a bijection between the two hom-sets, so
    -- isomorphic graphs receive equally many homomorphisms from every graph.
    rintro V W _ _ G H ⟨e⟩ m F -
    exact Nat.card_congr
      { toFun f := e.toHom.comp f
        invFun f := e.symm.toHom.comp f
        left_inv _ := by ext a; simp
        right_inv _ := by ext a; simp }
  symm := by
    intro V W _ _ G H h m F hF
    exact (h F hF).symm
  trans := by
    intro U V W _ _ _ G H K h h' m F hF
    exact (h F hF).trans (h' F hF)

@[inherit_doc homIndRel]
scoped notation:50 G " ≡[" 𝓕 "] " H => GraphIsoRelaxation.Rel (homIndRel 𝓕) G H

end Lax871432.HomomorphismIndistinguishability
end

-- Lax119563.UncoloredWitnessUpperBound
section
open Lax871432.HomomorphismCounts Lax871432.HomomorphismIndistinguishability
  Lax119563.TreewidthClasses

namespace Lax119563.UncoloredWitnessUpperBound

/-- **Witness size upper bound for uncolored graphs.** If graphs `G` and `H` with at most `n`
vertices each are not homomorphism indistinguishable over the graphs of treewidth at most
`k`, then some graph of treewidth at most `k` with at most `2 ^ (C n ^ (k - 1) log₂ n)`
vertices has different numbers of homomorphisms to `G` and to `H`. -/
axiom uncolored_witness_upper_bound (k : ℕ) (hk : 2 ≤ k) :
    ∃ C : ℕ, ∀ n : ℕ, 2 ≤ n →
      ∀ {V W : Type} [Fintype V] [Fintype W] (G : SimpleGraph V) (H : SimpleGraph W),
        Fintype.card V ≤ n → Fintype.card W ≤ n → ¬ (G ≡[treewidthClass k] H) →
        ∃ (m : ℕ) (F : SimpleGraph (Fin m)), (treewidthClass k).Mem F ∧
          homCount F G ≠ homCount F H ∧ m ≤ 2 ^ (C * n ^ (k - 1) * Nat.log 2 n)

end Lax119563.UncoloredWitnessUpperBound
end
