-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Group.Defs
import Mathlib.Algebra.Order.Monoid.Unbundled.WithTop
import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Analysis.Convex.Hull
import Mathlib.Analysis.SpecialFunctions.Log.Base
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Log.NegMulLog
import Mathlib.Analysis.SpecialFunctions.Pow.NthRootLemmas
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Connectivity.Connected
import Mathlib.Combinatorics.SimpleGraph.DegreeSum
import Mathlib.Combinatorics.SimpleGraph.DeleteEdges
import Mathlib.Combinatorics.SimpleGraph.Finite
import Mathlib.Combinatorics.SimpleGraph.Maps
import Mathlib.Combinatorics.SimpleGraph.Sum
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Finite.Sum
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Lattice.Fold
import Mathlib.Data.Finset.Max
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Finset.Sigma
import Mathlib.Data.Finset.Sort
import Mathlib.Data.Finsupp.Defs
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Fin
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.List.Basic
import Mathlib.Data.List.Chain
import Mathlib.Data.List.Count
import Mathlib.Data.List.FinRange
import Mathlib.Data.List.GetD
import Mathlib.Data.List.OfFn
import Mathlib.Data.NNRat.Lemmas
import Mathlib.Data.NNReal.Basic
import Mathlib.Data.Nat.Basic
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Nat.Find
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Nat.Log
import Mathlib.Data.Nat.Pairing
import Mathlib.Data.Nat.Size
import Mathlib.Data.Nat.Sqrt
import Mathlib.Data.Rat.Cast.Order
import Mathlib.Data.Rat.Defs
import Mathlib.Data.Rat.Floor
import Mathlib.Data.Real.Archimedean
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Basic
import Mathlib.Data.Set.Card
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse
import Mathlib.LinearAlgebra.Matrix.PosDef
import Mathlib.Logic.Equiv.Fin.Basic
import Mathlib.Logic.Equiv.Prod
import Mathlib.Tactic.DeriveFintype

-- Lax633021.LinearRelaxation
section
namespace Lax633021.LinearRelaxation

/-- The coordinate sets of the level-`r` relaxation. -/
abbrev Coordinate (n r : ℕ) := {A : Finset (Fin n) // A.card ≤ r + 2}

/-- A vector with precisely the coordinates used by the relaxation. -/
abbrev MomentVector (n r : ℕ) := Coordinate n r → ℝ

/-- Read a coordinate, returning zero outside the truncated coordinate domain. -/
def value {n r : ℕ} (y : MomentVector n r) (A : Finset (Fin n)) : ℝ :=
  if h : A.card ≤ r + 2 then y ⟨A, h⟩ else 0

/-- The indicator encoding of a vertex set. -/
def indicator {n : ℕ} (r : ℕ) (I : Finset (Fin n)) : MomentVector n r :=
  fun A => if A.val ⊆ I then 1 else 0

end Lax633021.LinearRelaxation
end

-- Lax633021.ComponentTable
section
namespace Lax633021.ComponentTable

variable {n m : ℕ} {Q : Type} [AddCommMonoid Q]

abbrev SetOfVertices (n : ℕ) := Finset (Fin n)

def mass (w : Fin n → ℕ) (S : SetOfVertices n) := ∑ v ∈ S, w v

def join (S : Fin m → SetOfVertices n) := Finset.univ.biUnion S

/-- The free sets in the children are disjoint from the new boundary. -/
structure Table (n m : ℕ) (Q : Type) [AddCommMonoid Q]
    (ok : SetOfVertices n → Prop) where
  heavy : SetOfVertices n
  part : Fin m → SetOfVertices n
  separate : ∀ i j, i ≠ j → Disjoint (part i) (part j)
  outside : ∀ i, Disjoint heavy (part i)
  state : Fin m → SetOfVertices n → Q
  tests : Set (Q → Prop)
  accepts : Q → Prop
  parent_test : accepts ∈ tests
  decode : ∀ S, (∀ i, S i ⊆ part i) →
    (ok (heavy ∪ join S) ↔ accepts (∑ i, state i (S i)))
  refs : Finset Q
  covers : ∀ J, ok J → heavy ⊆ J → ∀ i, state i (J ∩ part i) ∈ refs

variable {ok : SetOfVertices n → Prop} (B : Table n m Q ok)

def child (i : Fin m) (a : Q) (S : SetOfVertices n) : Prop :=
  S ⊆ B.part i ∧ ∀ f ∈ B.tests, ∀ c, f (a + c) → f (B.state i S + c)

def compatible (a : Fin m → Q) : Prop :=
  (∀ i, a i ∈ B.refs) ∧ B.accepts (∑ i, a i)

end Lax633021.ComponentTable
end

-- Lax633021.CMSO
section
namespace Lax633021.CMSO
end Lax633021.CMSO
end

-- Lax759944.BinaryWordEncoding
section
set_option backward.isDefEq.respectTransparency false

namespace Lax759944.BinaryWordEncoding

/-- The finite alphabet used to encode lists of natural numbers. -/
inductive Symbol
  | separator
  | zero
  | one
  deriving DecidableEq, Fintype, Inhabited

/-- Encode one natural number, including the separator which begins it. -/
def encodeNat (n : ℕ) : List Symbol :=
  .separator :: n.bits.map (fun b => if b then .one else .zero)

/-- The canonical binary encoding of a finite list of natural numbers. -/
def encode (x : List ℕ) : List Symbol :=
  x.flatMap encodeNat

/-- The bit-size of a finite list of natural numbers. -/
def bitSize (x : List ℕ) : ℕ :=
  (encode x).length

end Lax759944.BinaryWordEncoding
end

-- Lax633021.GraphClasses
section
namespace Lax633021.GraphClasses
end Lax633021.GraphClasses
end

-- Lax633021.WeightedIndependentSet
section
namespace Lax633021.WeightedIndependentSet
end Lax633021.WeightedIndependentSet
end

-- Lax633021.InducedSubgraph
section
namespace Lax633021.InducedSubgraph
end Lax633021.InducedSubgraph
end

-- Lax633021.EdgeSublinearSeparators
section
namespace Lax633021.EdgeSublinearSeparators
end Lax633021.EdgeSublinearSeparators
end

-- Lax633021.RecursionDepth
section
namespace Lax633021.RecursionDepth
end Lax633021.RecursionDepth
end

-- Lax633021.WeightedCuts
section
namespace Lax633021.WeightedCuts

open ComponentTable Lax633021.LinearRelaxation

variable {n : ℕ}

noncomputable def hull (w : Fin n → ℕ) (ok : SetOfVertices n → Prop) (k l : ℕ) :=
  convexHull ℝ {z | ∃ J, ok J ∧ mass w J = k ∧ z = indicator l J}

noncomputable def score (w : Fin n → ℕ) (W A : SetOfVertices n)
    {l : ℕ} (z : MomentVector n l) :=
  ∑ v ∈ W, (w v : ℝ) * value z (insert v A)

end Lax633021.WeightedCuts
end

-- Lax633021.HeavyVertices
section
namespace Lax633021.HeavyVertices

open ComponentTable WeightedCuts Lax633021.LinearRelaxation

variable {n l : ℕ}

structure Query (w : Fin n → ℕ) (k β : ℕ) (U L : SetOfVertices n)
    (y : MomentVector n l) : Prop where
  target : 0 < k
  positive : 0 < β
  level : β ≤ l
  lights : L ⊆ U
  heavy : ∀ v ∈ U \ L, k < β * w v
  base : value y ∅ = 1
  nonneg : ∀ A, A ⊆ U → A.card ≤ l + 2 → 0 ≤ value y A
  mono : ∀ A, A ⊆ U → A.card ≤ l + 1 → ∀ v ∈ U, value y (insert v A) ≤ value y A
  total : ∀ A, A ⊆ U → A.card ≤ l + 1 → score w U A y = (k : ℝ) * value y A

def Candidate (β : ℕ) (U L : SetOfVertices n) (y : MomentVector n l)
    (T : SetOfVertices n) : Prop := T ⊆ U \ L ∧ T.card ≤ β ∧ 0 < value y T

def Saturated (β : ℕ) (U L : SetOfVertices n) (y : MomentVector n l)
    (T : SetOfVertices n) : Prop :=
  Candidate β U L y T ∧ ∀ v ∈ (U \ L) \ T, value y (insert v T) = 0

end Lax633021.HeavyVertices
end

-- Lax633021.TableRows
section
namespace Lax633021.TableRows

open ComponentTable

open scoped Classical

variable {n m : ℕ} {Q : Type} [AddCommMonoid Q] [Fintype Q]
    {P : SetOfVertices n → Prop} (B : Table n m Q P) (u : Fin m → Q → ℕ)

noncomputable def start (q : Q) : WithBot ℕ := if q = 0 then 0 else ⊥

noncomputable def advance (i : Fin m) (f : Q → WithBot ℕ) (q : Q) : WithBot ℕ :=
  ((Finset.univ ×ˢ B.refs).filter fun p : Q × Q => p.1 + p.2 = q).sup
    fun p => f p.1 + ↑(u i p.2)

inductive Rows : Finset (Fin m) → (Q → WithBot ℕ) → Prop
  | base : Rows ∅ start
  | step {I f} (i : Fin m) (fresh : i ∉ I) (prev : Rows I f) :
      Rows (insert i I) (advance B u i f)

/-- The stored backpointers yield a compatible sequence meeting the final row. -/
def Winner (a : Fin m → Q) : Prop :=
  compatible B a ∧ ∃ f, Rows B u Finset.univ f ∧
    ∀ q, B.accepts q → f q ≤ ↑(∑ i, u i (a i))

end Lax633021.TableRows
end

-- Lax633021.TargetSearch
section
namespace Lax633021.TargetSearch

/-- Try positive targets in decreasing order, falling back to the empty set. -/
def search {n : ℕ} (attempt : ℕ → Option (Finset (Fin n))) :
    ℕ → Finset (Fin n) × ℕ
  | 0 => (∅, 0)
  | k + 1 => match attempt (k + 1) with
    | some I => (I, k + 1)
    | none => search attempt k

end Lax633021.TargetSearch
end

-- Lax633021.WeightedTrace
section
namespace Lax633021.WeightedTrace

open ComponentTable WeightedCuts Lax633021.LinearRelaxation Lax633021.TargetSearch

variable {n : ℕ}

abbrev Family (n : ℕ) := SetOfVertices n → Prop

def Downward (P : Family n) := ∀ S J, S ⊆ J → P J → P S

abbrev Execution (n : ℕ) := Family n → SetOfVertices n → ℕ → Prop

/-- The table is formed by solving each child for each reference. -/
def Built (run : Execution n) (P : Family n) (T W S : SetOfVertices n) (u : ℕ) : Prop :=
  ∃ (m : ℕ) (Q : Type) (_ : AddCommMonoid Q) (_ : Fintype Q) (B : Table n m Q P)
      (X : Fin m → Q → SetOfVertices n) (b : Fin m → Q → ℕ) (a : Fin m → Q),
    (∀ i, ∀ q ∈ B.refs, run (child B i q) (X i q) (b i q)) ∧
    P B.heavy ∧ TableRows.Winner B b a ∧ T = B.heavy ∧ W = join B.part ∧
    S = B.heavy ∪ join (fun i => X i (a i)) ∧ u = ∑ i, b i (a i)

/-- Early return with heavy vertices, or a successful component test. -/
def Hit (w : Fin n → ℕ) (δ : ℚ) (run : Execution n) (P : Family n)
    (k : ℕ) (S : SetOfVertices n) : Prop :=
  (P S ∧ (1 - δ) * (k : ℚ) ≤ mass w S) ∨
    ∃ (T W : SetOfVertices n) (u l : ℕ) (A : SetOfVertices n) (y : MomentVector n l),
      Built run P T W S u ∧ 0 < value y A ∧
      score w W A y ≤ (u : ℝ) * value y A ∧
      ∃ β U L Z, HeavyVertices.Query w k β U L y ∧ HeavyVertices.Saturated β U L y T ∧
        T ⊆ A ∧ A ⊆ U ∧ A.card ≤ l + 1 ∧ Z ⊆ L ∧ W = L \ Z ∧
        score w Z A y ≤ δ * ((k : ℝ) - mass w T) * value y A

/-- The final region after the explicit constraints and heavy-set cuts.
Every point still in this region is excluded by a recorded component cut. -/
def Miss (w : Fin n → ℕ) (run : Execution n) (P : Family n) (k : ℕ) : Prop :=
  ∃ (l : ℕ) (region : Set (MomentVector n l)), hull w P k l ⊆ region ∧
    ∀ y ∈ region, ∃ T W S u A, Built run P T W S u ∧ T ⊆ A ∧ A.card ≤ l + 1 ∧
      (u : ℝ) * value y A < score w W A y

def Run (w : Fin n → ℕ) (δ : ℚ) : ℕ → Execution n
  | 0 => fun P S u => P S ∧ u = mass w S ∧ ∀ J, P J → mass w J ≤ u
  | h + 1 => fun P S u =>
    Downward P ∧ P ∅ ∧ ∃ attempt : ℕ → Option (SetOfVertices n),
      (∀ k, 0 < k → k ≤ mass w Finset.univ →
        match attempt k with
        | some X => Hit w δ (Run w δ h) P k X
        | none => Miss w (Run w δ h) P k) ∧
      search attempt (mass w Finset.univ) = (S, u)

end Lax633021.WeightedTrace
end

-- Lax633021.WeightedMachine
section
namespace Lax633021.WeightedMachine
end Lax633021.WeightedMachine
end

-- Lax633021.BufferedEllipsoid
section
namespace Lax633021.BufferedEllipsoid

open Matrix

def scale {K : Type} [Field K] {n : ℕ} (z : Fin n → K) : Fin n → K := fun i => z i / (4 * (n : K))

end Lax633021.BufferedEllipsoid
end

-- Lax633021.RationalCutBuffer
section
namespace Lax633021.RationalCutBuffer
end Lax633021.RationalCutBuffer
end

-- Lax109476.LinearProgram
section
namespace Lax109476.LinearProgram
end Lax109476.LinearProgram
end

-- Lax109476.RationalCertificates
section
namespace Lax109476.RationalCertificates
end Lax109476.RationalCertificates
end

-- Lax109476.RationalEncoding
section
namespace Lax109476.RationalEncoding

open Lax109476.LinearProgram Lax109476.RationalCertificates

/-- Encode a reduced rational by sign, magnitude, and denominator. -/
def encodeRational (q : ℚ) : List ℕ :=
  [if q.num < 0 then 1 else 0, q.num.natAbs, q.den]

end Lax109476.RationalEncoding
end

-- Lax633021.RoundedOracleSearch
section
namespace Lax633021.RoundedOracleSearch

open BufferedEllipsoid (scale)

open Lax109476.RationalEncoding (encodeRational)

open Lax759944.BinaryWordEncoding (bitSize)

open Matrix

def rationalNormal {n : ℕ} (a : Fin n → ℤ) : Fin n → ℚ := fun i => a i

end Lax633021.RoundedOracleSearch
end

-- Lax633021.ExactSearch
section
namespace Lax633021.ExactSearch

open Matrix Lax633021.RoundedOracleSearch Lax633021.RationalCutBuffer

variable {n d m : ℕ} {R : Type}

abbrev Row (n : ℕ) := Fin (n+1) → ℤ

abbrev Oracle (n : ℕ) (R : Type) := (Fin n → ℚ) → R ⊕ Row n

def lift (x : Fin n → ℚ) : Fin (n+1) → ℚ := Fin.cons 1 x

def eval (a : Row n) (x : Fin n → ℚ) : ℚ := rationalNormal a ⬝ᵥ lift x

def Spec (H : ℕ) (target : (Fin n → ℚ) → Prop) (good : R → Prop)
    (oracle : Oracle n R) :=
  ∀ x, match oracle x with
    | .inl r => good r
    | .inr a => (∀ i, (a i).natAbs ≤ H) ∧ 0 < eval a x ∧
        ∀ z, target z → eval a z ≤ 0

end Lax633021.ExactSearch
end

-- Lax633021.InterfaceTypes
section
namespace Lax633021.InterfaceTypes

open CMSO

structure Side (b : ℕ) where
  V : Type
  [finite : Finite V]
  vertex : V → Prop
  incident : V → V → Prop
  mark : V → Fin b → Prop

attribute [instance] Side.finite

variable {b : ℕ}

end Lax633021.InterfaceTypes
end

-- Lax633021.BoundaryPieces
section
namespace Lax633021.BoundaryPieces

open CMSO

structure Piece (b : ℕ) where
  V : Type
  [finite : Finite V]
  graph : SimpleGraph V
  label : Fin b ↪ V

attribute [instance] Piece.finite

variable {b : ℕ}

end Lax633021.BoundaryPieces
end

-- Lax633021.LinearPieces
section
namespace Lax633021.LinearPieces
end Lax633021.LinearPieces
end

-- Lax633021.BoundaryTables
section
namespace Lax633021.BoundaryTables

open BoundaryPieces LinearPieces CMSO

structure Context (b : ℕ) where
  V : Type
  [finite : Finite V]
  graph : SimpleGraph V
  edges : Fin b → V → Prop

attribute [instance] Context.finite

variable {b m : ℕ}

end Lax633021.BoundaryTables
end

-- Lax633021.GraphTables
section
namespace Lax633021.GraphTables
end Lax633021.GraphTables
end

-- Lax633021.RealSeparators
section
namespace Lax633021.RealSeparators
end Lax633021.RealSeparators
end

-- Lax633021.WeightedOracle
section
namespace Lax633021.WeightedOracle
end Lax633021.WeightedOracle
end

-- Lax633021.WeightedSearch
section
namespace Lax633021.WeightedSearch

open ComponentTable WeightedTrace WeightedCuts GraphTables

open WeightedOracle RealSeparators BoundaryTables CMSO ExactSearch

open Lax633021.GraphClasses Lax633021.LinearRelaxation

variable {n : ℕ}

def dim (n l : ℕ) := Fintype.card (Coordinate n l) + 2

noncomputable def decode (l : ℕ) (x : Fin (dim n l) → ℚ) : MomentVector n l :=
  fun A => x (Fin.castAdd 2 (Fintype.equivFin _ A))

def target (w : Fin n → ℕ) (P : Family n) (k l : ℕ) (z : Fin (dim n l) → ℚ) :=
  (∀ i, 0 ≤ z i ∧ z i ≤ 1) ∧ decode l z ∈ hull w P k l

def height (r : ℕ) (w : Fin n → ℕ) (k β : ℕ) :=
  let M := mass w Finset.univ
  2 + 2*M + k + β*(M*M) + 2*r*k*M

def Legal (r : ℕ) (w : Fin n → ℕ) (δ : ℚ) (h : ℕ) (P : Family n)
    (k β s : ℕ) (oracle : Oracle (dim n (β+s)) (SetOfVertices n)) :=
  Spec (height r w k β) (target w P k (β+s)) (Hit w δ (Run w δ h) P k) oracle

end Lax633021.WeightedSearch
end

-- Lax633021.WeightedRecursion
section
namespace Lax633021.WeightedRecursion

open ComponentTable WeightedTrace GraphTables BoundaryTables CMSO WeightedOracle

open WeightedSearch ExactSearch RealSeparators InducedSubgraph WeightedMachine

open Lax633021.GraphClasses Lax633021.EdgeSublinearSeparators

open Lax633021.WeightedIndependentSet Lax633021.RecursionDepth

variable {n : ℕ}

def Schedule (r : ℕ) (w : Fin n → ℕ) (δ : ℚ) (h : ℕ) (P : Family n)
    (β s : ℕ) (oracles : ℕ → Oracle (dim n (β+s)) (SetOfVertices n)) :=
  ∀ k, 0 < k → k ≤ mass w Finset.univ → Legal r w δ h P k β s (oracles k)

end Lax633021.WeightedRecursion
end
