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

end Lax461425.HomomorphismPolynomials
end

-- Lax461425.PatternWidths
section
namespace Lax461425.PatternWidths
end Lax461425.PatternWidths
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

/-- Families computed by matrix-symmetric ABPs of polynomial vertex-orbit size. No bound on
the total size or the degree is imposed. -/
def InSymVBP {K : Type*} [CommSemiring K] (f : MatrixFamily K) : Prop :=
  ∃ b : ℕ → ℕ, PolynomiallyBounded b ∧ ∀ n, ∃ G : ABP (Fin n × Fin n) K,
    G.Computes (f n) ∧ G.IsMatrixSymmetric ∧ G.orbitSize ≤ b n

end Lax461425.SymmetricABPs
end

-- Lax461425.ABPsForPatterns
section
namespace Lax461425.ABPsForPatterns
end Lax461425.ABPsForPatterns
end

-- Lax461425.HomomorphismSpanning
section
namespace Lax461425.HomomorphismSpanning
end Lax461425.HomomorphismSpanning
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
end Lax461425.SkewCircuitCharacterisation
end

-- Lax461425.SymmetricABPCharacterisation
section
namespace Lax461425.SymmetricABPCharacterisation

open SymmetricABPs SymmetricFamilies SymmetricClasses SymmetricVNP

/-- Symmetric polynomial-orbit skew-circuit families have symmetric
polynomial-orbit ABPs. -/
axiom inSymVBP_of_inSymVS {K : Type*} [Field K] [CharZero K] (f : MatrixFamily K)
    (hf : InSymVS f) : InSymVBP f

end Lax461425.SymmetricABPCharacterisation
end
