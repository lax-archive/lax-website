-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.MvPolynomial.Basic
import Mathlib.Algebra.MvPolynomial.Rename
import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Nat.Choose.Basic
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

/-- Rename the variable of a label along `π`, keeping constants and operations fixed. -/
def map (π : V → V) : GateLabel V K → GateLabel V K
  | var x => var (π x)
  | const c => const c
  | add => add
  | mul => mul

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

/-- `C.ComputesAt g p`: the gate `g` computes the polynomial `p`. A sum or product gate
computes the sum or product of polynomials `q h` computed at its children `h`, counted with
multiplicity. -/
inductive ComputesAt [CommSemiring K] (C : Circuit V K) : C.Gate → MvPolynomial V K → Prop
  | var {g : C.Gate} {x : V} : C.label g = .var x → C.ComputesAt g (MvPolynomial.X x)
  | const {g : C.Gate} {c : K} : C.label g = .const c → C.ComputesAt g (MvPolynomial.C c)
  | add {g : C.Gate} (q : C.Gate → MvPolynomial V K) : C.label g = .add →
      (∀ h, 0 < C.wire g h → C.ComputesAt h (q h)) → C.ComputesAt g (∑ h, C.wire g h • q h)
  | mul {g : C.Gate} (q : C.Gate → MvPolynomial V K) : C.label g = .mul →
      (∀ h, 0 < C.wire g h → C.ComputesAt h (q h)) → C.ComputesAt g (∏ h, q h ^ C.wire g h)

/-- The circuit computes the polynomial `p` at its output gate. -/
def Computes [CommSemiring K] (p : MvPolynomial V K) : Prop :=
  C.ComputesAt C.out p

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

/-- The permutation `σ` of the gates is a circuit automorphism extending the renaming `π` of
the variables. -/
def Extends (C : Circuit V K) (σ : C.Gate ≃ C.Gate) (π : V → V) : Prop :=
  (∀ g, C.label (σ g) = (C.label g).map π) ∧ ∀ g h, C.wire (σ g) (σ h) = C.wire g h

variable {n : ℕ} (C : Circuit (Fin n × Fin n) K)

/-- Every element of `Γₙ` extends to a circuit automorphism. -/
def IsMatrixSymmetric : Prop :=
  ∀ γ : Γ n, ∃ σ : C.Gate ≃ C.Gate, Extends C σ (actVar γ)

/-- The orbit of a gate under the circuit automorphisms extending elements of `Γₙ`. -/
def orbit (g : C.Gate) : Set C.Gate :=
  {g' | ∃ (γ : Γ n) (σ : C.Gate ≃ C.Gate), Extends C σ (actVar γ) ∧ σ g = g'}

/-- The maximum size of an orbit of a gate. -/
noncomputable def orbitSize : ℕ :=
  Finset.univ.sup fun g => (orbit C g).ncard

end Lax461425.MatrixSymmetry
end

-- Lax461425.SymmetricFamilies
section
namespace Lax461425.SymmetricFamilies

open MatrixSymmetry

/-- Polynomials in the variables of an `n × n` matrix. -/
abbrev MatrixPolynomial (n : ℕ) (K : Type*) [CommSemiring K] :=
  MvPolynomial (Fin n × Fin n) K

/-- A one-parameter family of polynomials in square matrix variables. -/
abbrev MatrixFamily (K : Type*) [CommSemiring K] :=
  ∀ n : ℕ, MatrixPolynomial n K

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

-- Lax461425.ReducedRigid
section
namespace Lax461425.ReducedRigid
end Lax461425.ReducedRigid
end

-- Lax461425.Rigidification
section
namespace Lax461425.Rigidification
end Lax461425.Rigidification
end

-- Lax461425.CircuitProperties
section
namespace Lax461425.CircuitProperties

open Circuits

open scoped Classical

/-- At most one incoming wire of a product gate comes from a noninput gate. -/
def IsSkew {V K : Type*} (C : Circuit V K) : Prop :=
  ∀ g, C.label g = .mul → ∑ h, (if (C.label h).IsInput then 0 else C.wire g h) ≤ 1

end Lax461425.CircuitProperties
end

-- Lax461425.SymmetricClasses
section
open Lax461425.CircuitProperties

namespace Lax461425.SymmetricClasses

open Circuits MatrixSymmetry SymmetricFamilies

/-- A polynomial bound, including finitely many exceptional indices. -/
def PolynomiallyBounded (q : ℕ → ℕ) : Prop :=
  ∃ c d : ℕ, ∀ n, q n ≤ c * (n + 1) ^ d

/-- Polynomial gate-orbit witnesses satisfying an additional circuit property. -/
def InSymClass {K : Type*} [CommSemiring K]
    (P : ∀ n, Circuit (Fin n × Fin n) K → Prop) (f : MatrixFamily K) : Prop :=
  ∃ b : ℕ → ℕ, PolynomiallyBounded b ∧ ∀ n, ∃ C : Circuit (Fin n × Fin n) K,
    C.Computes (f n) ∧ IsMatrixSymmetric C ∧ MatrixSymmetry.orbitSize C ≤ b n ∧ P n C

/-- Symmetric polynomial-orbit skew circuits. -/
def InSymVS {K : Type*} [CommSemiring K] (f : MatrixFamily K) : Prop :=
  InSymClass (fun _ C => IsSkew C) f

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

variable {n : ℕ} (G : ABP (Fin n × Fin n) K)

end ABP

open SymmetricFamilies SymmetricClasses SymmetricVNP

end Lax461425.SymmetricABPs
end

-- Lax461425.SkewFromABP
section
namespace Lax461425.SkewFromABP
end Lax461425.SkewFromABP
end

-- Lax461425.Supports
section
namespace Lax461425.Supports
end Lax461425.Supports
end

-- Lax461425.SupportTheorem
section
namespace Lax461425.SupportTheorem
end Lax461425.SupportTheorem
end

-- Lax461425.SkewCircuitCharacterisation
section
namespace Lax461425.SkewCircuitCharacterisation

open Circuits CircuitProperties MatrixSymmetry Supports

open SymmetricFamilies SymmetricClasses SymmetricVNP SymmetricABPs HomomorphismPolynomials

open PatternWidths

/-- `symVS` consists of the families spanned by homomorphism polynomials of patterns of
bounded pathwidth. -/
axiom characterisation {K : Type*} [Field K] [CharZero K] (f : MatrixFamily K) :
    InSymVS f ↔ ∃ k : ℕ, ∀ n,
      f n ∈ Submodule.span K {q | ∃ F : Pattern, PathwidthLE k F ∧ hom K F n = q}

end Lax461425.SkewCircuitCharacterisation
end
