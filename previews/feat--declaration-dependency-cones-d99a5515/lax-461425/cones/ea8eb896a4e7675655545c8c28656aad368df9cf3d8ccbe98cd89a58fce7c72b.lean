-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.MvPolynomial.Basic
import Mathlib.Algebra.MvPolynomial.Rename
import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card
import Mathlib.GroupTheory.Perm.Basic
import Mathlib.LinearAlgebra.Span.Defs
import Mathlib.Logic.Relation
import Mathlib.Order.Lattice.Nat

-- Lax183560.PathDecomposition
section
namespace Lax183560.PathDecomposition

/-- A path decomposition indexed by a finite linear order. -/
structure PathDecomposition {V : Type} (G : SimpleGraph V) where
  length : ℕ
  bag : Fin length → Finset V
  vertex_mem_bag : ∀ v : V, ∃ i, v ∈ bag i
  edge_mem_bag : ∀ ⦃u v : V⦄, G.Adj u v →
    ∃ i, u ∈ bag i ∧ v ∈ bag i
  bag_indices_interval : ∀ v : V, ∀ i j l : Fin length,
    (i ≤ j ∧ j ≤ l ∧ v ∈ bag i ∧ v ∈ bag l) → v ∈ bag j

end Lax183560.PathDecomposition
end

-- Lax183560.Pathwidth
section
namespace Lax183560.Pathwidth

open Lax183560.PathDecomposition

/-- Existence of a path decomposition with bags of size at most `k + 1`. -/
def HasPathwidthAtMost {V : Type} (G : SimpleGraph V) (k : ℕ) : Prop :=
  ∃ D : PathDecomposition G, ∀ i, (D.bag i).card ≤ k + 1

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
namespace Lax228581
end Lax228581

namespace Lax228581.Treewidth
end Lax228581.Treewidth

namespace Lax228581.Treewidth.TreeDecomposition
end Lax228581.Treewidth.TreeDecomposition
end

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

open Circuits

/-- The group `Γₙ = Symₙ × Symₙ` permuting rows and columns. -/
abbrev Γ (n : ℕ) := Equiv.Perm (Fin n) × Equiv.Perm (Fin n)

/-- The action of `Γₙ` on the variables: `(σ, τ) x_{i,j} = x_{σ(i), τ(j)}`. -/
def actVar {n : ℕ} (γ : Γ n) (x : Fin n × Fin n) : Fin n × Fin n :=
  (γ.1 x.1, γ.2 x.2)

variable {V K : Type*}

variable {n : ℕ} (C : Circuit (Fin n × Fin n) K)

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

/-- The homomorphism polynomial `hom_{F,n}` in the variables `x_{i,j}` for `i, j ∈ [n]`. -/
noncomputable def hom (K : Type*) [CommSemiring K] (F : Pattern) (n : ℕ) :
    MatrixPolynomial n K :=
  ∑ hA : F.A → Fin n, ∑ hB : F.B → Fin n, ∏ a, ∏ b, MvPolynomial.X (hA a, hB b) ^ F.mult a b

end Lax461425.HomomorphismPolynomials
end

-- Lax461425.PatternWidths
section
namespace Lax461425.PatternWidths

open HomomorphismPolynomials

/-- The pattern has pathwidth at most `k`: its underlying simple graph has a path
decomposition with bags of size at most `k + 1`. -/
def PathwidthLE (k : ℕ) (F : Pattern) : Prop :=
  Lax183560.Pathwidth.HasPathwidthAtMost (underlying F) k

end Lax461425.PatternWidths
end

-- Lax461425.CircuitProperties
section
namespace Lax461425.CircuitProperties
end Lax461425.CircuitProperties
end

-- Lax461425.SymmetricClasses
section
namespace Lax461425.SymmetricClasses
end Lax461425.SymmetricClasses
end

-- Lax461425.SymmetricVNP
section
namespace Lax461425.SymmetricVNP
end Lax461425.SymmetricVNP
end

-- Lax461425.SymmetricABPs
section
namespace Lax461425.SymmetricABPs

open Circuits MatrixSymmetry HomomorphismPolynomials

/-- An affine linear form, with an explicit coefficient for every variable. -/
structure AffineForm (V K : Type*) where
  constant : K
  coeff : V → K

/-- The polynomial represented by an affine form. -/
noncomputable def AffineForm.polynomial {V K : Type*} [Fintype V] [CommSemiring K]
    (a : AffineForm V K) : MvPolynomial V K :=
  MvPolynomial.C a.constant + ∑ x, MvPolynomial.C (a.coeff x) * MvPolynomial.X x

/-- A finite directed acyclic ABP. Every vertex occurs on a source-to-sink path. -/
structure ABP (V K : Type*) where
  Vertex : Type
  [fintypeVertex : Fintype Vertex]
  [decEqVertex : DecidableEq Vertex]
  edge : Vertex → Vertex → Prop
  [decEdge : DecidableRel edge]
  label : Vertex → Vertex → AffineForm V K
  source : Vertex
  sink : Vertex
  source_no_incoming : ∀ v, ¬ edge v source
  sink_no_outgoing : ∀ v, ¬ edge sink v
  acyclic : ∀ v, ¬ Relation.TransGen edge v v
  source_reaches : ∀ v, Relation.ReflTransGen edge source v
  reaches_sink : ∀ v, Relation.ReflTransGen edge v sink

attribute [instance] ABP.fintypeVertex ABP.decEqVertex ABP.decEdge

namespace ABP

variable {V K : Type*} (G : ABP V K)

/-- A bounded vertex sequence. Acyclic paths have fewer edges than there are vertices. -/
abbrev PathData := (l : Fin (Fintype.card G.Vertex)) × (Fin (l.val + 1) → G.Vertex)

/-- A vertex sequence traverses directed edges from the source to `v`. -/
def IsPathTo (v : G.Vertex) (p : G.PathData) : Prop :=
  p.2 0 = G.source ∧ p.2 (Fin.last p.1.val) = v ∧
    ∀ i : Fin p.1.val, G.edge (p.2 i.castSucc) (p.2 i.succ)

/-- All directed paths from the source to a specified vertex. -/
abbrev PathTo (v : G.Vertex) := {p : G.PathData // G.IsPathTo v p}

noncomputable instance (v : G.Vertex) : Fintype (G.PathTo v) := Fintype.ofFinite _

/-- The product of the labels along a path with any endpoint. -/
noncomputable def pathWeightTo [Fintype V] [CommSemiring K] {v : G.Vertex}
    (p : G.PathTo v) : MvPolynomial V K :=
  ∏ i : Fin p.1.1.val,
    (G.label (p.1.2 i.castSucc) (p.1.2 i.succ)).polynomial

/-- The sum of all source-to-`v` path weights. -/
noncomputable def polynomialAt [Fintype V] [CommSemiring K] (v : G.Vertex) :
    MvPolynomial V K := ∑ p : G.PathTo v, G.pathWeightTo p

/-- The sum of the weights of all source-to-sink paths. -/
noncomputable def polynomial [Fintype V] [CommSemiring K] : MvPolynomial V K :=
  G.polynomialAt G.sink

/-- The ABP computes the given polynomial. -/
def Computes [Fintype V] [CommSemiring K] (p : MvPolynomial V K) : Prop :=
  G.polynomial = p

/-- An ABP automorphism extending a renaming of the variables. Values of labels on
nonedges are immaterial. -/
def Extends [Fintype V] [CommSemiring K] (σ : G.Vertex ≃ G.Vertex) (π : V → V) : Prop :=
  σ G.source = G.source ∧ σ G.sink = G.sink ∧
    (∀ u v, G.edge (σ u) (σ v) ↔ G.edge u v) ∧
    ∀ u v, G.edge u v →
      (G.label (σ u) (σ v)).polynomial = MvPolynomial.rename π (G.label u v).polynomial

variable {n : ℕ} (G : ABP (Fin n × Fin n) K)

/-- Every matrix-variable permutation extends to an ABP automorphism. -/
def IsMatrixSymmetric [CommSemiring K] : Prop :=
  ∀ γ : Γ n, ∃ σ : G.Vertex ≃ G.Vertex, G.Extends σ (actVar γ)

/-- The vertex orbit under all extending ABP automorphisms. -/
def orbit [CommSemiring K] (v : G.Vertex) : Set G.Vertex :=
  {w | ∃ (γ : Γ n) (σ : G.Vertex ≃ G.Vertex), G.Extends σ (actVar γ) ∧ σ v = w}

/-- The largest vertex orbit under all extending ABP automorphisms. -/
noncomputable def orbitSize [CommSemiring K] : ℕ :=
  Finset.univ.sup fun v => (G.orbit v).ncard

end ABP

open SymmetricFamilies SymmetricClasses SymmetricVNP

end Lax461425.SymmetricABPs
end

-- Lax461425.ABPsForPatterns
section
namespace Lax461425.ABPsForPatterns

open SymmetricABPs HomomorphismPolynomials PatternWidths

/-- Homomorphism polynomials of patterns of pathwidth at most `k` have matrix-symmetric ABPs
with vertex orbits of size at most `n^(k+1)`. -/
axiom exists_abp {K : Type*} [CommSemiring K] {n k : ℕ} (hn : 1 ≤ n)
    (F : Pattern) (hF : PathwidthLE k F) :
    ∃ G : ABP (Fin n × Fin n) K,
      G.Computes (hom K F n) ∧ G.IsMatrixSymmetric ∧ G.orbitSize ≤ n ^ (k + 1)

end Lax461425.ABPsForPatterns
end
