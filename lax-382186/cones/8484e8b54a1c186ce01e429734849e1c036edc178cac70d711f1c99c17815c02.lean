-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Algebra.Defs
import Mathlib.Algebra.BigOperators.Finprod
import Mathlib.Algebra.BigOperators.Group.Multiset.Basic
import Mathlib.Algebra.CharZero.Defs
import Mathlib.Algebra.Field.Defs
import Mathlib.Algebra.Ring.Defs
import Mathlib.Algebra.Ring.Hom.Defs
import Mathlib.Algebra.Ring.Rat
import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Connectivity.Connected
import Mathlib.Data.Finite.Sum
import Mathlib.Data.Finset.Basic
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Sym.Sym2
import Mathlib.Order.Lattice.Nat

-- Lax382186.Embeddings
section
namespace Lax382186.Embeddings
end Lax382186.Embeddings
end

-- Lax382186.SGraphs
section
namespace Lax382186.SGraphs

/-- An `S`-graph: a non-empty finite vertex type with a symmetric
`S`-valued edge valuation. -/
structure SGraph (S : Type) [CommSemiring S] where
  /-- The vertices. -/
  V : Type
  /-- There are finitely many vertices. -/
  [finite : Finite V]
  /-- There is at least one vertex. -/
  [nonempty : Nonempty V]
  /-- The annotation `π u v` of the (possible) edge between `u` and `v`. -/
  π : V → V → S
  /-- The annotation is symmetric. -/
  symm : ∀ u v, π u v = π v u

attribute [instance] SGraph.finite SGraph.nonempty

namespace SGraph

variable {S : Type} [CommSemiring S]

/-- The annotation of an unordered pair `{u, v}` of vertices. -/
def weight (G : SGraph S) : Sym2 G.V → S :=
  Sym2.lift ⟨G.π, G.symm⟩

end SGraph

end Lax382186.SGraphs
end

-- Lax382186.FirstOrderLogic
section
namespace Lax382186.FirstOrderLogic

open Lax382186.SGraphs

/-- Negation-free first-order formulas over `{E}` with equality and
disequality, in the variables `x₀, x₁, …`. -/
inductive Formula : Type
  /-- The relational atom `E xᵢ xⱼ`. -/
  | rel (i j : ℕ) : Formula
  /-- The equality atom `xᵢ = xⱼ`. -/
  | eq (i j : ℕ) : Formula
  /-- The disequality atom `xᵢ ≠ xⱼ`. -/
  | ne (i j : ℕ) : Formula
  /-- Conjunction `φ ∧ ψ`. -/
  | and (φ ψ : Formula) : Formula
  /-- Disjunction `φ ∨ ψ`. -/
  | or (φ ψ : Formula) : Formula
  /-- Existential quantification `∃ xᵢ φ`. -/
  | ex (i : ℕ) (φ : Formula) : Formula
  /-- Universal quantification `∀ xᵢ φ`. -/
  | all (i : ℕ) (φ : Formula) : Formula

namespace Formula

open Classical in
/-- The semiring semantics `π_G⟦φ⟧` of `φ` in the `S`-graph `G` under the
assignment `a` of vertices to variables. -/
noncomputable def eval {S : Type} [CommSemiring S] (G : SGraph S) :
    Formula → (ℕ → G.V) → S
  | rel i j, a => G.π (a i) (a j)
  | eq i j, a => if a i = a j then 1 else 0
  | ne i j, a => if a i = a j then 0 else 1
  | and φ ψ, a => eval G φ a * eval G ψ a
  | or φ ψ, a => eval G φ a + eval G ψ a
  | ex i φ, a => ∑ᶠ v : G.V, eval G φ (Function.update a i v)
  | all i φ, a => ∏ᶠ v : G.V, eval G φ (Function.update a i v)

/-- The free variables. -/
def freeVars : Formula → Finset ℕ
  | rel i j | eq i j | ne i j => {i, j}
  | and φ ψ | or φ ψ => freeVars φ ∪ freeVars ψ
  | ex i φ | all i φ => (freeVars φ).erase i

/-- All variables occurring in the formula, free or bound. -/
def vars : Formula → Finset ℕ
  | rel i j | eq i j | ne i j => {i, j}
  | and φ ψ | or φ ψ => vars φ ∪ vars ψ
  | ex i φ | all i φ => insert i (vars φ)

/-- The quantifier rank: the largest number of nested quantifiers. -/
def qr : Formula → ℕ
  | rel _ _ | eq _ _ | ne _ _ => 0
  | and φ ψ | or φ ψ => max (qr φ) (qr ψ)
  | ex _ φ | all _ φ => qr φ + 1

/-- A sentence has no free variables. -/
def IsSentence (φ : Formula) : Prop :=
  φ.freeVars = ∅

/-- Existential positive formulas: no universal quantifier and no
disequality. -/
def IsExistentialPositive : Formula → Prop
  | rel _ _ | eq _ _ => True
  | ne _ _ => False
  | and φ ψ | or φ ψ => IsExistentialPositive φ ∧ IsExistentialPositive ψ
  | ex _ φ => IsExistentialPositive φ
  | all _ _ => False

/-- The value `π_G⟦φ⟧ ∈ S` of a sentence `φ` (evaluated at an arbitrary
assignment, on which it does not depend). -/
noncomputable def value {S : Type} [CommSemiring S] (G : SGraph S) (φ : Formula) : S :=
  φ.eval G fun _ => Classical.arbitrary G.V

end Formula

/-- `G ≡^S_𝓛 H`: every sentence of the fragment `𝓛` has the same value in
`G` and in `H`. -/
def LogicallyEquivalent (S : Type) [CommSemiring S] (𝓛 : Formula → Prop)
    (G H : SGraph S) : Prop :=
  ∀ φ : Formula, φ.IsSentence → 𝓛 φ → φ.value G = φ.value H

end Lax382186.FirstOrderLogic
end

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

end Pattern

namespace LabelledPattern

variable {L : Type}

end LabelledPattern

end Lax382186.Patterns
end

-- Lax382186.HomomorphismCounts
section
namespace Lax382186.HomomorphismCounts

open Lax382186.SGraphs Lax382186.Patterns

variable {S : Type} [CommSemiring S]

/-- The value `∏_{uv ∈ E(F)} π_G(f u, f v)` of a map `f : V(F) → V(G)`. -/
def mapValue (F : Pattern) (G : SGraph S) (f : F.V → G.V) : S :=
  (F.edges.map fun e => G.weight (Sym2.map f e)).prod

/-- The `S`-homomorphism count `hom_S(F, G)`. -/
noncomputable def hom (F : Pattern) (G : SGraph S) : S :=
  ∑ᶠ f : F.V → G.V, mapValue F G f

variable (S) in
/-- `G` and `H` are homomorphism indistinguishable over the class of pattern
graphs satisfying `P`. -/
def HomIndistinguishable (P : Pattern → Prop) (G H : SGraph S) : Prop :=
  ∀ F : Pattern, P F → hom F G = hom F H

variable (S) in
/-- `G ≡^S_{tw k} H`: equal counts from all pattern graphs of treewidth at
most `k`. -/
def HomEquivTw (k : ℕ) (G H : SGraph S) : Prop :=
  HomIndistinguishable S (fun F => F.tw ≤ k) G H

variable (S) in
/-- `G ≡^S_{td k} H`: equal counts from all pattern graphs of treedepth at
most `k`. -/
def HomEquivTd (k : ℕ) (G H : SGraph S) : Prop :=
  HomIndistinguishable S (fun F => F.td ≤ k) G H

end Lax382186.HomomorphismCounts
end

-- Lax382186.SemiringProperties
section
namespace Lax382186.SemiringProperties
end Lax382186.SemiringProperties
end

-- Lax382186.MainTheorem
section
namespace Lax382186.MainTheorem

open Lax382186.SGraphs Lax382186.HomomorphismCounts Lax382186.FirstOrderLogic
  Lax382186.SemiringProperties Lax382186.Embeddings

variable (S : Type) [CommSemiring S] [Nontrivial S]

/-- Item 1. -/
axiom existentialPositive :
    (∀ (k : ℕ) (G H : SGraph S),
      LogicallyEquivalent S (fun φ => φ.IsExistentialPositive ∧ φ.vars.card ≤ k + 1) G H ↔
        HomEquivTw S k G H) ∧
    (∀ (k : ℕ) (G H : SGraph S),
      LogicallyEquivalent S (fun φ => φ.IsExistentialPositive ∧ φ.qr ≤ k) G H ↔
        HomEquivTd S k G H)

end Lax382186.MainTheorem
end
