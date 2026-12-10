-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Defs
import Mathlib.Algebra.MvPolynomial.Basic
import Mathlib.Algebra.MvPolynomial.Rename
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Connectivity.Connected
import Mathlib.Combinatorics.SimpleGraph.Maps
import Mathlib.Combinatorics.SimpleGraph.Subgraph
import Mathlib.Combinatorics.SimpleGraph.Sum
import Mathlib.Data.Finite.Sum
import Mathlib.Data.Set.Card
import Mathlib.GroupTheory.Perm.Basic
import Mathlib.LinearAlgebra.Span.Defs
import Mathlib.Logic.Relation
import Mathlib.Order.SetNotation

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

-- Lax461425.Oddomorphisms
section
namespace Lax461425.Oddomorphisms

open Lax871432.GraphClasses

variable {V W : Type*} {F : SimpleGraph V} {G : SimpleGraph W}

/-- The neighbours of `a` in `F` that `φ` maps to `x`, i.e. `N_F(a) ∩ φ⁻¹(x)`. -/
def neighborsOver (φ : F →g G) (a : V) (x : W) : Set V :=
  {b | F.Adj a b ∧ φ b = x}

/-- `a` is `φ`-even: it has an even number of neighbours over every neighbour of `φ a`. -/
def IsEven (φ : F →g G) (a : V) : Prop :=
  ∀ x, G.Adj (φ a) x → Even (neighborsOver φ a x).ncard

/-- `a` is `φ`-odd: it has an odd number of neighbours over every neighbour of `φ a`. -/
def IsOdd (φ : F →g G) (a : V) : Prop :=
  ∀ x, G.Adj (φ a) x → Odd (neighborsOver φ a x).ncard

/-- `φ` is an oddomorphism: every vertex is `φ`-even or `φ`-odd, and every fibre contains an
odd number of `φ`-odd vertices. -/
structure IsOddomorphism (φ : F →g G) : Prop where
  even_or_odd : ∀ a, IsEven φ a ∨ IsOdd φ a
  odd_card_fibre : ∀ x, Odd {a | φ a = x ∧ IsOdd φ a}.ncard

/-- `φ` is a weak oddomorphism: its restriction to some subgraph of `F` is an oddomorphism. -/
def IsWeakOddomorphism (φ : F →g G) : Prop :=
  ∃ F' : F.Subgraph, IsOddomorphism (φ.comp F'.hom)

/-- `𝓕` is closed under weak oddomorphisms: the target of a weak oddomorphism from a member
is a member. -/
def IsWeakOddomorphismClosed (𝓕 : GraphClass) : Prop :=
  ∀ {V W : Type} [Finite V] [Finite W] {F : SimpleGraph V} {G : SimpleGraph W} (φ : F →g G),
    IsWeakOddomorphism φ → 𝓕.Mem F → 𝓕.Mem G

end Lax461425.Oddomorphisms
end

-- Lax68.GraphMinors
section
set_option autoImplicit false

namespace Lax68.GraphMinors

structure MinorModel {W V : Type*}
    (H : SimpleGraph W) (G : SimpleGraph V) where
  branchSet : W → Set V
  connected : ∀ w, (G.induce (branchSet w)).Connected
  disjoint :
    ∀ {u v}, u ≠ v →
      Disjoint (branchSet u) (branchSet v)
  adjacent :
    ∀ {u v}, H.Adj u v →
      ∃ x ∈ branchSet u, ∃ y ∈ branchSet v, G.Adj x y

def IsMinor {W V : Type*}
    (H : SimpleGraph W) (G : SimpleGraph V) : Prop :=
  Nonempty (MinorModel H G)

end Lax68.GraphMinors
end

-- Lax871432.Contractions
section
namespace Lax871432
end Lax871432

namespace Lax871432.Contractions
end Lax871432.Contractions

namespace Lax871432.Contractions.Contraction
end Lax871432.Contractions.Contraction
end

-- Lax871432.ClosureProperties
section
open Lax871432.Contractions Lax871432.GraphClasses

namespace Lax871432.ClosureProperties

/-- `𝓕` is *minor-closed* if every minor of a member is a member. -/
def IsMinorClosed (𝓕 : GraphClass) : Prop :=
  ∀ {V W : Type} [Finite V] [Finite W] {F : SimpleGraph V} (K : SimpleGraph W),
    Lax68.GraphMinors.IsMinor K F → 𝓕.Mem F → 𝓕.Mem K

end Lax871432.ClosureProperties
end

-- Lax461425.NonUniformClosure
section
namespace Lax461425.NonUniformClosure

open HomomorphismPolynomials Oddomorphisms Lax871432.GraphClasses Lax871432.ClosureProperties
  Lax68.GraphMinors

/-- `γ(G) = ∑_v 2^(deg v - 1)`, the number of vertices of a CFI graph of `G`. -/
noncomputable def cfiSize {V : Type*} [Fintype V] (G : SimpleGraph V) : ℕ :=
  ∑ v, 2 ^ ((G.neighborSet v).ncard - 1)

/-- The linear span of the homomorphism polynomials `hom_{F,N}` of the patterns `F ∈ 𝓕`. -/
noncomputable def homSpan (K : Type*) [CommSemiring K] (𝓕 : GraphClass) (N : ℕ) :
    Submodule K (MvPolynomial (Fin N × Fin N) K) :=
  Submodule.span K {q | ∃ F : Pattern, 𝓕.Mem (underlying F) ∧ hom K F N = q}

/-- If `𝓕` contains `K₁` and is closed under minors and weak oddomorphisms, `G ∉ 𝓕` is
connected, and `G` is a minor of (the underlying simple graph of) `F`, then `hom_{F,N}` is not
a linear combination of homomorphism polynomials of patterns in `𝓕`, for all `N ≥ γ(G)`. -/
axiom hom_not_mem_homSpan {K : Type*} [Field K] [CharZero K] (𝓕 : GraphClass)
    (hK₁ : 𝓕.Mem (⊥ : SimpleGraph (Fin 1))) (hminor : IsMinorClosed 𝓕)
    (hodd : IsWeakOddomorphismClosed 𝓕) {V : Type} [Fintype V] (G : SimpleGraph V)
    (hG : G.Connected) (hGF : ¬ 𝓕.Mem G) (F : Pattern) (hF : IsMinor G (underlying F))
    {N : ℕ} (hN : cfiSize G ≤ N) :
    hom K F N ∉ homSpan K 𝓕 N

end Lax461425.NonUniformClosure
end
