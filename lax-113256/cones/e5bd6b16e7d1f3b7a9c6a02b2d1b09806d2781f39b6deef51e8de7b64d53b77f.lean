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

/-- Maximum cut value among the cuts at the nodes of a branch tree. -/
def BinaryTree.cutWidth {α : Type} [DecidableEq α]
    (measure : Finset α → ℕ) : BinaryTree α → ℕ
  | .leaf a => measure {a}
  | .fork left right =>
      max (measure ((left.leaves ++ right.leaves).toFinset))
        (max (left.cutWidth measure) (right.cutWidth measure))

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

noncomputable def unitWeight (G : CubicGraph) : Weight G.n := by
  classical exact fun u v => if G.graph.Adj u v then 1 else 0

noncomputable def cut (G : CubicGraph) (S : Side G.n) : ℕ :=
  (Lax920634.EdgeExpansion.edgeBoundary G.graph (S : Set (Fin G.n))).ncard

def Order {n : ℕ} (l : List (Fin n)) : Prop := l.Perm (List.finRange n)

def Expands (G : CubicGraph) (H D : ℕ) : Prop := ∀ S : Side G.n,
  H * S.card * (G.n - S.card) ≤ D * G.n^2 * cut G S

end Lax113256.WidthInstances
end

-- Lax183560.Branchwidth
section
namespace Lax183560.Branchwidth

open Lax183560.BranchDecompositions

/-- Number of vertices incident with an edge in `A` and an edge outside `A`. -/
noncomputable def middleSize {V : Type} [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) (A : Finset (Sym2 V)) : ℕ :=
  {v : V | (∃ e : Sym2 V, e ∈ G.edgeSet ∧ e ∈ A ∧ v ∈ e) ∧
    (∃ e : Sym2 V, e ∈ G.edgeSet ∧ e ∉ A ∧ v ∈ e)}.ncard

/-- A branch decomposition with every middle set of size at most `k`. -/
noncomputable def HasBranchwidthAtMost {V : Type} [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) (k : ℕ) : Prop := by
  classical
  exact G.edgeSet = ∅ ∨
    ∃ t : BranchDecompositions.BinaryTree (Sym2 V),
      t.Valid G.edgeFinset ∧
      t.cutWidth (middleSize G) ≤ k

/-- The minimum middle-set width of an edge branch decomposition. -/
noncomputable def branchwidth {V : Type} [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) : ℕ :=
  sInf {k | HasBranchwidthAtMost G k}

end Lax183560.Branchwidth
end

-- Lax183560.CutRank
section
namespace Lax183560.CutRank

/-- Binary rank of the adjacency matrix across a cut. -/
noncomputable def cutRank {V : Type} [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) (A : Finset V) : ℕ := by
  classical
  let M : Matrix {v : V // v ∈ A} {v : V // v ∉ A} (ZMod 2) :=
    fun u v => if G.Adj u v then 1 else 0
  exact M.rank

end Lax183560.CutRank
end

-- Lax183560.Rankwidth
section
namespace Lax183560.Rankwidth

open Lax183560.BranchDecompositions Lax183560.CutRank

/-- Existence of a vertex branch decomposition of cut-rank at most `k`. -/
def HasRankwidthAtMost {V : Type} [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) (k : ℕ) : Prop :=
  IsEmpty V ∨
    ∃ t : BranchDecompositions.BinaryTree V,
      t.Valid Finset.univ ∧
      t.cutWidth (cutRank G) ≤ k

/-- The minimum maximum binary cut-rank. -/
noncomputable def rankwidth {V : Type} [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) : ℕ :=
  sInf {k | HasRankwidthAtMost G k}

end Lax183560.Rankwidth
end

-- Lax271696.CliqueExpr
section
namespace Lax271696.CliqueExpr

variable {n k : ℕ}

/-- A `k`-expression over the vertex names `Fin n`: a single labelled
vertex, disjoint union, edge addition between two label classes, or
relabelling one class into another. -/
inductive Expr (n k : ℕ) : Type
  /-- The vertex `v`, carrying label `l`. -/
  | leaf (v : Fin n) (l : Fin k)
  /-- Disjoint union `⊕`. -/
  | union (e₁ e₂ : Expr n k)
  /-- `η i j`: join every vertex of class `i` to every vertex of class `j`. -/
  | addEdges (i j : Fin k) (e : Expr n k)
  /-- `ρ i j`: move class `i` into class `j`. -/
  | relabel (i j : Fin k) (e : Expr n k)

/-- The vertex names created by the leaves, in order. -/
def leafIds : Expr n k → List (Fin n)
  | .leaf v _ => [v]
  | .union e₁ e₂ => leafIds e₁ ++ leafIds e₂
  | .addEdges _ _ e => leafIds e
  | .relabel _ _ e => leafIds e

/-- The vertex set of an expression. -/
def verts : Expr n k → Finset (Fin n)
  | .leaf v _ => {v}
  | .union e₁ e₂ => verts e₁ ∪ verts e₂
  | .addEdges _ _ e => verts e
  | .relabel _ _ e => verts e

/-- The label classes of an expression: `cls e i` is the set of vertices
of `e` currently carrying label `i`. -/
def cls : Expr n k → Fin k → Finset (Fin n)
  | .leaf v l, i => if i = l then {v} else ∅
  | .union e₁ e₂, i => cls e₁ i ∪ cls e₂ i
  | .addEdges _ _ e, i => cls e i
  | .relabel i j e, t => if t = j then cls e i ∪ cls e j else if t = i then ∅ else cls e t

/-- The graph an expression evaluates to. -/
def graph : Expr n k → SimpleGraph (Fin n)
  | .leaf _ _ => ⊥
  | .union e₁ e₂ => graph e₁ ⊔ graph e₂
  | .addEdges i j e => graph e ⊔ SimpleGraph.fromRel fun u v => u ∈ cls e i ∧ v ∈ cls e j
  | .relabel _ _ e => graph e

/-- Well-formedness of the operations: `addEdges` joins two *different*
classes, the standard restriction on `η`. -/
def opsOk : Expr n k → Bool
  | .leaf _ _ => true
  | .union e₁ e₂ => opsOk e₁ && opsOk e₂
  | .addEdges i j e => (i != j) && opsOk e
  | .relabel _ _ e => opsOk e

/-- A valid expression: the leaves create pairwise distinct vertices —
which is what makes the two sides of every `⊕` disjoint — and the
operations are well formed. -/
structure Valid (e : Expr n k) : Prop where
  /-- No vertex name is created twice. -/
  nodup : (leafIds e).Nodup
  /-- Every `addEdges` joins two different classes. -/
  ops : opsOk e = true

/-- A `k`-expression *for* `G`: valid, and at the root it has created
every vertex and exactly the edges of `G`. -/
structure ValidFor (e : Expr n k) (G : SimpleGraph (Fin n)) : Prop extends Valid e where
  /-- The root creates every vertex. -/
  verts_eq : verts e = Finset.univ
  /-- The root evaluates to `G`. -/
  graph_eq : graph e = G

end Lax271696.CliqueExpr
end

-- Lax528502.MimWidth
section
namespace Lax528502.MimWidth

open Lax183560

variable {V : Type} [Fintype V] [DecidableEq V]

/-- Pairs are oriented from the cut side to its complement. Between the two
endpoint sets, the only edges are the matching pairs themselves. -/
structure InducedMatching (G : SimpleGraph V) (X : Finset V) (M : Finset (V × V)) : Prop where
  sides : ∀ e ∈ M, e.1 ∈ X ∧ e.2 ∉ X
  induced : ∀ e ∈ M, ∀ f ∈ M, G.Adj e.1 f.2 ↔ e = f

/-- The largest induced matching across a cut. -/
noncomputable def cutMim (G : SimpleGraph V) (X : Finset V) : ℕ := by
  classical
  exact (Finset.univ.filter (InducedMatching G X)).sup Finset.card

/-- A branch decomposition of width at most the specified bound. The empty
tree is available precisely when the vertex type is empty. -/
def Decomposes (G : SimpleGraph V) (k : ℕ) : Option (BranchDecompositions.BinaryTree V) → Prop
  | none => IsEmpty V
  | some T => T.Valid Finset.univ ∧ T.cutWidth (cutMim G) ≤ k

/-- The minimum width of a branch decomposition. -/
noncomputable def mimWidth (G : SimpleGraph V) : ℕ :=
  sInf {k | ∃ T, Decomposes G k T}

end Lax528502.MimWidth
end

-- Lax825442.CliqueWidth
section
namespace Lax825442.CliqueWidth

open Lax271696.CliqueExpr

/-- A valid `k`-expression builds a numbered copy of `G`. -/
def HasCliqueWidthAtMost {V : Type} [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) (k : ℕ) : Prop :=
  Fintype.card V = 0 ∨
    ∃ e : Expr (Fintype.card V) k,
      ValidFor e (G.comap (Fintype.equivFin V).symm)

/-- The minimum number of labels in a valid expression for `G`. -/
noncomputable def cliqueWidth {V : Type} [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) : ℕ :=
  sInf {k | HasCliqueWidthAtMost G k}

end Lax825442.CliqueWidth
end

-- Lax113256.LayoutParameters
section
namespace Lax113256.LayoutParameters

open Lax113256.WidthInstances Lax113256.Hierarchies

open Lax183560 Lax271696.CliqueExpr

noncomputable section

def linearWidth {n : ℕ} (f : Side n → ℕ) : ℕ :=
  sInf {k | ∃ l : List (Fin n), Order l ∧ ∀ i : ℕ, f (l.take i).toFinset ≤ k}

def treeWidthOfCut {n : ℕ} (f : Side n → ℕ) : ℕ :=
  sInf {k | n = 0 ∨ ∃ T : BranchDecompositions.BinaryTree (Fin n), T.Valid Finset.univ ∧ T.cutWidth f ≤ k}

def bisection (G : CubicGraph) : ℕ := sInf {k | ∃ S : Side G.n, S.card = G.n/2 ∧ cut G S ≤ k}

def arrangement (G : CubicGraph) : ℕ := sInf {k | ∃ l : List (Fin G.n), Order l ∧
  (∑ i ∈ Finset.range G.n, cut G (l.take i).toFinset) ≤ k}

def hoodCount (G : CubicGraph) (S : Side G.n) : ℕ := by
  classical
  exact (S.powerset.image (fun X => (Finset.univ \ S).filter fun v => ∃ u ∈ X, G.graph.Adj u v)).card

/-- The matching is induced in the entire graph, including edges on either side. -/
def cutSim (G : CubicGraph) (S : Side G.n) : ℕ := by
  classical
  exact (Finset.univ.filter fun M : Finset (Fin G.n × Fin G.n) =>
    Lax528502.MimWidth.InducedMatching G.graph S M ∧
    ∀ e ∈ M, ∀ f ∈ M, e ≠ f → ¬ G.graph.Adj e.1 f.1 ∧ ¬ G.graph.Adj e.2 f.2).sup Finset.card

def Linear {n k : ℕ} : Expr n k → Prop
  | .leaf _ _ => True
  | .union l r => Linear l ∧ Linear r ∧ ((leafIds l).length = 1 ∨ (leafIds r).length = 1)
  | .addEdges _ _ e | .relabel _ _ e => Linear e

def linearCliqueWidth (G : CubicGraph) : ℕ :=
  sInf {k | G.n = 0 ∨ ∃ e : Expr G.n k, Linear e ∧ ValidFor e G.graph}

inductive Parameter where
  | branchwidth | carvingWidth | minimumBisection | minimumLinearArrangement
  | rankWidth | linearRankWidth | mimWidth | linearMimWidth | simWidth | linearSimWidth
  | cliqueWidth | linearCliqueWidth | booleanWidth | linearBooleanWidth

def Parameter.value (P : Parameter) (G : CubicGraph) : ℝ :=
  match P with
  | .branchwidth => Branchwidth.branchwidth G.graph
  | .carvingWidth => treeWidthOfCut (cut G)
  | .minimumBisection => bisection G
  | .minimumLinearArrangement => arrangement G
  | .rankWidth => Rankwidth.rankwidth G.graph
  | .linearRankWidth => linearWidth (CutRank.cutRank G.graph)
  | .mimWidth => Lax528502.MimWidth.mimWidth G.graph
  | .linearMimWidth => linearWidth (Lax528502.MimWidth.cutMim G.graph)
  | .simWidth => treeWidthOfCut (cutSim G)
  | .linearSimWidth => linearWidth (cutSim G)
  | .cliqueWidth => Lax825442.CliqueWidth.cliqueWidth G.graph
  | .linearCliqueWidth => Lax113256.LayoutParameters.linearCliqueWidth G
  | .booleanWidth => Real.logb 2 (treeWidthOfCut (hoodCount G))
  | .linearBooleanWidth => Real.logb 2 (linearWidth (hoodCount G))

end

end Lax113256.LayoutParameters
end

-- Lax113256.LayoutBounds
section
namespace Lax113256.LayoutBounds

open Lax113256.Hierarchies Lax113256.WidthInstances Lax113256.LayoutParameters

def scale (P : Parameter) (G : CubicGraph) : ℕ :=
  match P with
  | .minimumLinearArrangement => max 1 G.n
  | _ => 1

structure Estimates (P : Parameter) : Prop where
  upper : ∀ (G : CubicGraph) (b : ℕ), HasLoad (unitWeight G) b →
    P.value G ≤ (scale P G : ℝ)*(b+2)
  lower : ∀ (G : CubicGraph) (H D : ℕ), 2 ≤ G.n → 0 < H → 0 < D → H ≤ G.n → Expands G H D →
    (H:ℝ)*scale P G ≤ 1000*D*(P.value G+scale P G)

/-- The decomposition and label comparisons for the other 12 objectives. -/
axiom decomposition_widths (P : Parameter) (hb : P ≠ .minimumBisection)
    (ha : P ≠ .minimumLinearArrangement) : Estimates P

end Lax113256.LayoutBounds
end
