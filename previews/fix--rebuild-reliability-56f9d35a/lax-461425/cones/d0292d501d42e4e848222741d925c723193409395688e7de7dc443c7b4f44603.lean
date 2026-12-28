-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.MvPolynomial.Basic
import Mathlib.Algebra.MvPolynomial.Rename
import Mathlib.Analysis.SpecialFunctions.Log.Base
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.Set.Card
import Mathlib.Data.Set.Finite.List
import Mathlib.GroupTheory.Perm.Basic
import Mathlib.Logic.Relation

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

/-- The gates `p 0, …, p m` form a path: each `p (i + 1)` is a child of `p i`. -/
def IsPath {m : ℕ} (p : Fin (m + 1) → C.Gate) : Prop :=
  ∀ i : Fin m, 0 < C.wire (p i.castSucc) (p i.succ)

/-- The maximum length of a path. -/
noncomputable def depth : ℕ :=
  sSup {m | ∃ p : Fin (m + 1) → C.Gate, C.IsPath p}

/-- No two distinct input gates carry the same label, and no two distinct internal gates carry
the same label and the same multiset of children. -/
def IsReduced : Prop :=
  (∀ g g', (C.label g).IsInput → C.label g = C.label g' → g = g') ∧
    ∀ g g', ¬ (C.label g).IsInput → C.label g = C.label g' → C.wire g = C.wire g' → g = g'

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

/-- The action of `Γₙ` on `[n] ⊎ [n]`: rows on the left, columns on the right. -/
def actPoint {n : ℕ} (γ : Γ n) : Fin n ⊕ Fin n → Fin n ⊕ Fin n :=
  Sum.map γ.1 γ.2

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

/-- The homomorphism polynomial `hom_{F,n}` in the variables `x_{i,j}` for `i, j ∈ [n]`. -/
noncomputable def hom (K : Type*) [CommSemiring K] (F : Pattern) (n : ℕ) :
    MatrixPolynomial n K :=
  ∑ hA : F.A → Fin n, ∑ hB : F.B → Fin n, ∏ a, ∏ b, MvPolynomial.X (hA a, hB b) ^ F.mult a b

end Lax461425.HomomorphismPolynomials
end

-- Lax461425.Supports
section
namespace Lax461425.Supports

open Circuits MatrixSymmetry

variable {K : Type*} {n : ℕ} (C : Circuit (Fin n × Fin n) K)

/-- `S` supports `g`: every circuit automorphism extending an element of `Γₙ` that fixes `S`
pointwise fixes `g`. -/
def IsSupport (g : C.Gate) (S : Set (Fin n ⊕ Fin n)) : Prop :=
  ∀ (γ : Γ n) (σ : C.Gate ≃ C.Gate), (∀ x ∈ S, actPoint γ x = x) → Extends C σ (actVar γ) → σ g = g

/-- The least `k` such that every gate has a support of size at most `k`. -/
noncomputable def supportSize : ℕ :=
  sInf {k | ∀ g, ∃ S, IsSupport C g S ∧ S.ncard ≤ k}

/-- `sup(g)`, the intersection of all supports of `g` of size at most `supportSize C`. Supports
of unbounded size are excluded: e.g. the complement of a single point always has a trivial
pointwise stabiliser, hence trivially supports every gate, and intersecting with it would
collapse `sup(g)` to the empty set regardless of `g`. -/
def minSupport (g : C.Gate) : Set (Fin n ⊕ Fin n) :=
  {x | ∀ S, IsSupport C g S → S.ncard ≤ supportSize C → x ∈ S}

/-- The number of support-changing wires on the path `p 0, …, p m`. -/
noncomputable def supportChanges {m : ℕ} (p : Fin (m + 1) → C.Gate) : ℕ :=
  {i : Fin m | ¬ minSupport C (p i.succ) ⊆ minSupport C (p i.castSucc)}.ncard

/-- The maximum number of support-changing wires on a path if the support size is less than
`n / 2`, and the depth otherwise. -/
noncomputable def supportDepth : ℕ :=
  if 2 * supportSize C < n then
    sSup {c | ∃ (m : ℕ) (p : Fin (m + 1) → C.Gate), C.IsPath p ∧ supportChanges C p = c}
  else
    C.depth

end Lax461425.Supports
end

-- Lax461425.DepthHierarchy
section
namespace Lax461425.DepthHierarchy

open Circuits MatrixSymmetry Supports HomomorphismPolynomials

/-- The words over `Fin n` of length at most `Δ` whose length satisfies `p`. -/
abbrev Words (Δ n : ℕ) (p : ℕ → Prop) : Type :=
  {w : List (Fin n) // w.length ≤ Δ ∧ p w.length}

instance (Δ n : ℕ) (p : ℕ → Prop) : Finite (Words Δ n p) :=
  ((List.finite_length_le (Fin n) Δ).subset fun _ hw => hw.1).to_subtype

/-- The full `n`-ary tree `T_{Δ,n}` of depth `Δ`: its vertices are the words over `Fin n` of
length at most `Δ`, words of even length on the left and of odd length on the right, and a word
`w` is adjacent to the words `w ++ [i]`. -/
noncomputable def fullTree (Δ n : ℕ) : Pattern where
  A := Words Δ n Even
  B := Words Δ n Odd
  fintypeA := Fintype.ofFinite _
  fintypeB := Fintype.ofFinite _
  decEqA := inferInstance
  decEqB := inferInstance
  mult a b := by
    classical
    exact if (∃ i, b.1 = a.1 ++ [i]) ∨ ∃ i, a.1 = b.1 ++ [i] then 1 else 0

/-- Every reduced matrix-symmetric circuit of support depth `≤ Δ` computing `hom_{T_{Δ,n},n}`
has orbit size at least `n ^ (log₂ n - Δ log₂ log₂ n - 3)`. -/
axiom orbitSize_ge {K : Type*} [Field K] [CharZero K] {Δ n : ℕ} (hΔ : 1 ≤ Δ) (hn : 20 ≤ n)
    (C : Circuit (Fin n × Fin n) K) (hC : C.Computes (hom K (fullTree Δ n) n))
    (hred : C.IsReduced) (hsym : IsMatrixSymmetric C) (hdepth : supportDepth C ≤ Δ) :
    (n : ℝ) ^ (Real.logb 2 n - Δ * Real.logb 2 (Real.logb 2 n) - 3) ≤ orbitSize C

end Lax461425.DepthHierarchy
end
