-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Connectivity.Connected
import Mathlib.Data.Finite.Sum
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Sym.Sym2
import Mathlib.Order.Lattice.Nat

-- Lax183560.AncestorForest
section
namespace Lax183560.AncestorForest

/-- A strict ancestor relation of a rooted forest on `V`. -/
structure AncestorForest (V : Type) where
  ancestor : V → V → Prop
  transitive : IsTrans V ancestor
  irreflexive : Std.Irrefl ancestor
  ancestors_linearly_ordered : ∀ u v w : V,
    (ancestor u w ∧ ancestor v w) → (u = v ∨ ancestor u v ∨ ancestor v u)

end Lax183560.AncestorForest
end

-- Lax183560.TreeDepth
section
namespace Lax183560.TreeDepth

open Lax183560.AncestorForest

/-- `G` lies in the closure of a forest of vertex height at most `k`. -/
def HasTreedepthAtMost {V : Type} (G : SimpleGraph V) (k : ℕ) : Prop :=
  ∃ F : AncestorForest V,
    (∀ ⦃u v : V⦄, G.Adj u v → (F.ancestor u v ∨ F.ancestor v u)) ∧
    ∃ rank : V → Fin k,
      ∀ ⦃u v : V⦄, F.ancestor u v → rank u < rank v

/-- The minimum height of a rooted forest whose closure contains `G`. -/
noncomputable def treedepth {V : Type} [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) : ℕ :=
  sInf {k | HasTreedepthAtMost G k}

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

/-- The treewidth of a finite simple graph: the least `w` such that the
graph has a tree decomposition with bags of at most `w + 1` vertices. -/
noncomputable def treewidth {V : Type} [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) : ℕ :=
  sInf {w | HasTreewidthAtMost G w}

end Lax228581.Treewidth
end

-- Lax382186.Patterns
section
namespace Lax382186.Patterns

/-- A pattern graph: a non-empty finite multigraph, possibly with loops. -/
structure Pattern where
  /-- The vertices. -/
  V : Type
  /-- There are finitely many vertices. -/
  [finite : Finite V]
  /-- There is at least one vertex. -/
  [nonempty : Nonempty V]
  /-- The edges, a finite multiset of unordered pairs; `s(v, v)` is a
  loop. -/
  edges : Multiset (Sym2 V)

attribute [instance] Pattern.finite Pattern.nonempty

/-- A pattern graph with a label `label l` on a vertex for each label name
`l : L`. -/
structure LabelledPattern (L : Type) extends Pattern where
  /-- The vertex carrying the label `l`. -/
  label : L → V

namespace Pattern

/-- The underlying simple graph: `u` and `v` are adjacent if they are
distinct and joined by at least one edge. -/
def underlying (F : Pattern) : SimpleGraph F.V :=
  SimpleGraph.fromRel fun u v => s(u, v) ∈ F.edges

open Classical in
/-- The treewidth of a pattern graph, i.e. of its underlying simple
graph. -/
noncomputable def tw (F : Pattern) : ℕ :=
  haveI := Fintype.ofFinite F.V
  Lax228581.Treewidth.treewidth F.underlying

open Classical in
/-- The treedepth of a pattern graph, i.e. of its underlying simple
graph. -/
noncomputable def td (F : Pattern) : ℕ :=
  haveI := Fintype.ofFinite F.V
  Lax183560.TreeDepth.treedepth F.underlying

/-- An unlabelled pattern graph, viewed as a labelled pattern graph with no
labels. -/
def unlabelled (F : Pattern) : LabelledPattern Empty where
  toPattern := F
  label := Empty.elim

end Pattern

namespace LabelledPattern

variable {L : Type}

/-- The relation identifying, for each label `l`, the vertex labelled `l`
in `F₁` with the vertex labelled `l` in `F₂`. -/
def GlueRel (F₁ F₂ : LabelledPattern L) : F₁.V ⊕ F₂.V → F₁.V ⊕ F₂.V → Prop :=
  fun x y => ∃ l, x = .inl (F₁.label l) ∧ y = .inr (F₂.label l)

/-- The gluing product `F₁[ā] · F₂[ā]`: the disjoint union of `F₁` and
`F₂` with the two vertices carrying each label identified. -/
def glue (F₁ F₂ : LabelledPattern L) : LabelledPattern L where
  V := Quot (GlueRel F₁ F₂)
  nonempty := (inferInstance : Nonempty (F₁.V ⊕ F₂.V)).map (Quot.mk _)
  edges :=
    F₁.edges.map (Sym2.map (Quot.mk _ ∘ Sum.inl)) +
      F₂.edges.map (Sym2.map (Quot.mk _ ∘ Sum.inr))
  label l := Quot.mk _ (.inl (F₁.label l))

/-- Remove one label: the pattern graph labelled by `Option L` loses the
label `none` and keeps the labels `some l`, now called `l`. -/
def forget (F : LabelledPattern (Option L)) : LabelledPattern L where
  toPattern := F.toPattern
  label l := F.label (some l)

/-- Two labelled pattern graphs with the same label names are isomorphic if
a bijection of their vertices maps the edge multiset of the first onto that
of the second and the vertex labelled `l` to the vertex labelled `l`. -/
def Isomorphic (F F' : LabelledPattern L) : Prop :=
  ∃ g : F.V ≃ F'.V,
    F.edges.map (Sym2.map g) = F'.edges ∧ ∀ l, g (F.label l) = F'.label l

end LabelledPattern

end Lax382186.Patterns
end

-- Lax382186.ConstructionTrees
section
namespace Lax382186.ConstructionTrees

open Lax382186.Patterns

/-- `Constructible k q F`: the `L`-labelled pattern graph `F` has a
`k`-construction tree of elimination depth at most `q`. -/
inductive Constructible (k : ℕ) : ℕ → {L : Type} → LabelledPattern L → Prop
  /-- A leaf: at most `k` labels, and every vertex carries a label. -/
  | leaf {q : ℕ} {L : Type} [Fintype L] (F : LabelledPattern L)
      (card_le : Fintype.card L ≤ k) (surj : Function.Surjective F.label) :
      Constructible k q F
  /-- A product node: the gluing product of two constructible pattern graphs
  with the same labels. -/
  | glue {q : ℕ} {L : Type} {F₁ F₂ : LabelledPattern L} :
      Constructible k q F₁ → Constructible k q F₂ → Constructible k q (F₁.glue F₂)
  /-- An elimination node: one label is removed, and the elimination depth
  grows by one. -/
  | forget {q : ℕ} {L : Type} {F : LabelledPattern (Option L)} :
      Constructible k q F → Constructible k (q + 1) F.forget
  /-- An extension (a product with a leaf of isolated labelled vertices,
  possibly renaming labels): `F'` arises from `F` by renaming the labels
  along the injective map `e` and adding fresh isolated vertices that carry
  exactly the new labels, of which there may be at most `k` in total. -/
  | extend {q : ℕ} {L L' : Type} [Fintype L'] {F : LabelledPattern L}
      (F' : LabelledPattern L') (e : L → L') (j : F.V → F'.V)
      (card_le : Fintype.card L' ≤ k) (he : Function.Injective e)
      (hj : Function.Injective j)
      (edges_eq : F'.edges = F.edges.map (Sym2.map j))
      (label_comp : ∀ l, F'.label (e l) = j (F.label l))
      (new_labelled : ∀ v, v ∉ Set.range j → ∃ l, l ∉ Set.range e ∧ F'.label l = v)
      (new_fresh : ∀ l, l ∉ Set.range e → F'.label l ∉ Set.range j) :
      Constructible k q F → Constructible k q F'
  /-- Constructibility does not depend on the names of the vertices. -/
  | iso {q : ℕ} {L : Type} {F F' : LabelledPattern L} :
      F.Isomorphic F' → Constructible k q F → Constructible k q F'

/-- The class `T^k_q` of `(k, q)`-constructible (unlabelled) pattern
graphs. -/
def InT (k q : ℕ) (F : Pattern) : Prop :=
  Constructible k q F.unlabelled

end Lax382186.ConstructionTrees
end

-- Lax382186.ConstructibleWidthDepth
section
namespace Lax382186.ConstructibleWidthDepth

open Lax382186.Patterns Lax382186.ConstructionTrees

/-- `F ∈ T^k_q` implies `tw(F) ≤ k - 1` and `td(F) ≤ q`. -/
axiom tw_le_and_td_le (k q : ℕ) (F : Pattern) (h : InT k q F) :
    F.tw ≤ k - 1 ∧ F.td ≤ q

end Lax382186.ConstructibleWidthDepth
end
