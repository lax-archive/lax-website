-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Walk.Basic
import Mathlib.Data.Set.Card
import Mathlib.Logic.Equiv.Fin.Basic
import Mathlib.ModelTheory.Basic
import Mathlib.ModelTheory.Satisfiability

-- Lax185574.FirstOrderTypes
section
namespace Lax185574.FirstOrderTypes

open FirstOrder FirstOrder.Language

universe u v w z

variable {L : Language.{u, v}}

/-- The quantifier rank of a formula: the nesting depth of its
quantifiers. -/
def quantifierRank {α : Type w} : {n : ℕ} → L.BoundedFormula α n → ℕ
  | _, .falsum => 0
  | _, .equal _ _ => 0
  | _, .rel _ _ => 0
  | _, .imp φ ψ => max (quantifierRank φ) (quantifierRank ψ)
  | _, .all φ => quantifierRank φ + 1

variable {V : Type z}

section

variable [L.Structure V]

end

end Lax185574.FirstOrderTypes
end

-- Lax185574.GaifmanGraph
section
namespace Lax185574
end Lax185574

namespace Lax185574.GaifmanGraph
end Lax185574.GaifmanGraph
end

-- Lax185574.LocalFormulas
section
namespace Lax185574.LocalFormulas

open FirstOrder FirstOrder.Language

universe u v w a

variable {L : Language.{u, v}}

/-- Two formulas are *equivalent on finite structures* if they hold of
the same tuples in every finite structure whose domain lies in the
universe `w`. -/
def FinitelyEquivalent {α : Type a} (φ ψ : L.Formula α) : Prop :=
  ∀ (M : Type w) [Finite M] [L.Structure M] (x : α → M), φ.Realize x ↔ ψ.Realize x

/-- The formula `φ(x₁, …, x_j)` with each `xᵢ` replaced by the term
`t i`, as a subformula with `n` bound variables in scope. -/
def instantiate {β : Type*} {j n : ℕ} (φ : L.Formula (Fin j))
    (t : Fin j → L.Term (β ⊕ Fin n)) : L.BoundedFormula β n :=
  (φ.subst t).relabel id

/-- The variable term in position `m` of a relation atom in `adj_σ`:
positions `0` and `1` are `x₁` and `x₂`, and position `m ≥ 2` is the
bound variable `x_{m+1}`. -/
def adjSlot {l : ℕ} (m : Fin l) : L.Term (Fin 2 ⊕ Fin (l - 2)) :=
  if h : m.val < 2 then Term.var (Sum.inl ⟨m.val, h⟩)
  else Term.var (Sum.inr ⟨m.val - 2, by omega⟩)

/-- The part of `adj_σ` for one relation symbol `R` of arity `l`:
`∃x₃ … ∃x_l ⋁_π R(x_{π(1)}, …, x_{π(l)})` if `l ≥ 2`, and falsum
otherwise. -/
noncomputable def adjVia {l : ℕ} (R : L.Relations l) : L.Formula (Fin 2) :=
  if 2 ≤ l then
    BoundedFormula.exs
      (BoundedFormula.iSup fun π : Equiv.Perm (Fin l) =>
        BoundedFormula.rel R fun m => adjSlot (π m))
  else ⊥

variable (L) in
/-- `adj_σ(x₁, x₂)`: the formula stating that `x₁` and `x₂` are adjacent
in the Gaifman graph. -/
noncomputable def adjFormula [Finite (Σ l, L.Relations l)] : L.Formula (Fin 2) :=
  ∼((Term.var (Sum.inl 0)).bdEqual (Term.var (Sum.inl 1))) ⊓
    BoundedFormula.iSup fun R : Σ l, L.Relations l => adjVia R.2

/-- The vertex `v_i` of the walk quantified in `dist(x₁, x₂) ≤ r`:
`v₀ = x₁`, and `v_i` for `i ≥ 1` is the `i`-th bound variable. -/
def walkVertex {r : ℕ} (i : Fin (r + 1)) : L.Term (Fin 2 ⊕ Fin r) :=
  Fin.cases (motive := fun _ => L.Term (Fin 2 ⊕ Fin r))
    (Term.var (Sum.inl 0)) (fun j => Term.var (Sum.inr j)) i

variable (L) in
/-- `dist(x₁, x₂) ≤ r`: there are `v₁, …, v_r` with `v_r = x₂` such that
each step of `x₁ = v₀, v₁, …, v_r` is an equality or an adjacency. -/
noncomputable def distFormula [Finite (Σ l, L.Relations l)] (r : ℕ) :
    L.Formula (Fin 2) :=
  BoundedFormula.exs
    (((walkVertex (L := L) (Fin.last r)).bdEqual (Term.var (Sum.inl 1))) ⊓
      BoundedFormula.iInf fun i : Fin r =>
        ((walkVertex (L := L) i.castSucc).bdEqual (walkVertex i.succ)) ⊔
          instantiate (adjFormula L) ![walkVertex i.castSucc, walkVertex i.succ])

variable (L) in
/-- The guard `y ∈ Ball_s(x̄)` of a local quantifier, where `x̄` are the
`k` free variables and `y` is the newly bound variable: the disjunction
over `i` of `dist(xᵢ, y) ≤ s`. -/
noncomputable def ballGuard [Finite (Σ l, L.Relations l)] (k s n : ℕ) :
    L.BoundedFormula (Fin k) (n + 1) :=
  BoundedFormula.iSup fun i : Fin k =>
    instantiate (distFormula L s) ![Term.var (Sum.inl i), Term.var (Sum.inr (Fin.last n))]

/-- `IsLocal r φ`: the formula `φ` with free variables `x̄ = x₁, …, x_k`
and `n` further bound variables in scope is `r`-local. It is built from
atoms by falsum, implication and quantifiers guarded by `Ball_s(x̄)` for
some `s ≤ r`. -/
inductive IsLocal [Finite (Σ l, L.Relations l)] (r : ℕ) {k : ℕ} :
    {n : ℕ} → L.BoundedFormula (Fin k) n → Prop
  /-- Falsum is local. -/
  | falsum {n : ℕ} : IsLocal r (BoundedFormula.falsum : L.BoundedFormula (Fin k) n)
  /-- Equality atoms are local. -/
  | equal {n : ℕ} (t₁ t₂ : L.Term (Fin k ⊕ Fin n)) :
      IsLocal r (BoundedFormula.equal t₁ t₂)
  /-- Relation atoms are local. -/
  | rel {n l : ℕ} (R : L.Relations l) (ts : Fin l → L.Term (Fin k ⊕ Fin n)) :
      IsLocal r (BoundedFormula.rel R ts)
  /-- Implications of local formulas are local. -/
  | imp {n : ℕ} {φ ψ : L.BoundedFormula (Fin k) n} :
      IsLocal r φ → IsLocal r ψ → IsLocal r (φ.imp ψ)
  /-- `∀y ∈ Ball_s(x̄) φ`, that is `∀y (y ∈ Ball_s(x̄) → φ)`, for `s ≤ r`. -/
  | all {n s : ℕ} {φ : L.BoundedFormula (Fin k) (n + 1)} :
      s ≤ r → IsLocal r φ → IsLocal r (∀' (ballGuard L k s n ⟹ φ))
  /-- `∃y ∈ Ball_s(x̄) φ`, that is `∃y (y ∈ Ball_s(x̄) ∧ φ)`, for `s ≤ r`. -/
  | ex {n s : ℕ} {φ : L.BoundedFormula (Fin k) (n + 1)} :
      s ≤ r → IsLocal r φ → IsLocal r (∃' (ballGuard L k s n ⊓ φ))

variable (L) in
/-- The sentence `∃x₁, …, x_m (⋀_{i < j} dist(xᵢ, xⱼ) > 2r' ∧ ⋀_i φ(xᵢ))`. -/
noncomputable def basicLocalSentence [Finite (Σ l, L.Relations l)] (r' m : ℕ)
    (φ : L.Formula (Fin 1)) : L.Sentence :=
  BoundedFormula.exs
    ((BoundedFormula.iInf fun p : {p : Fin m × Fin m // p.1 < p.2} =>
        ∼(instantiate (distFormula L (2 * r'))
          ![Term.var (Sum.inr p.1.1), Term.var (Sum.inr p.1.2)])) ⊓
      BoundedFormula.iInf fun i : Fin m => instantiate φ ![Term.var (Sum.inr i)])

/-- `IsBasicLocal r ψ`: the sentence `ψ` is basic `r`-local. -/
def IsBasicLocal [Finite (Σ l, L.Relations l)] (r : ℕ) (ψ : L.Sentence) : Prop :=
  ∃ r' ≤ r, ∃ (m : ℕ) (φ : L.Formula (Fin 1)),
    IsLocal r' φ ∧ ψ = basicLocalSentence L r' m φ

end Lax185574.LocalFormulas
end

-- Lax185574.GaifmanLocality
section
namespace Lax185574.GaifmanLocality

open FirstOrder FirstOrder.Language

open Lax185574.FirstOrderTypes Lax185574.LocalFormulas

universe u v w z

variable {L : Language.{u, v}}

/-- `IsBooleanCombination P φ`: the formula `φ` is a Boolean combination
of formulas satisfying `P`, built by falsum and implication. -/
inductive IsBooleanCombination {α : Type w} (P : L.Formula α → Prop) :
    L.Formula α → Prop
  /-- A constituent is a Boolean combination. -/
  | atom {φ : L.Formula α} : P φ → IsBooleanCombination P φ
  /-- Falsum is a Boolean combination. -/
  | falsum : IsBooleanCombination P ⊥
  /-- Implications of Boolean combinations are Boolean combinations. -/
  | imp {φ ψ : L.Formula α} :
      IsBooleanCombination P φ → IsBooleanCombination P ψ →
        IsBooleanCombination P (φ.imp ψ)

/-- The constituents of a Gaifman normal form with radius `h` and rank
bound `p`: `h`-local formulas and basic `h`-local sentences, each of
quantifier rank at most `p`. -/
def IsLocalConstituent [Finite (Σ l, L.Relations l)] (h p : ℕ) {n : ℕ}
    (χ : L.Formula (Fin n)) : Prop :=
  (IsLocal h χ ∧ quantifierRank χ ≤ p) ∨
    ∃ ψ : L.Sentence, IsBasicLocal h ψ ∧ quantifierRank ψ ≤ p ∧
      χ = ψ.relabel Empty.elim

/-- **Gaifman's locality theorem.** For all `α, q, k` there is a rank
bound `p` such that every formula of quantifier rank at most `q` with at
most `k` free variables, over a finite relational signature of arity at
most `α`, is equivalent to a Boolean combination of `7^q`-local formulas
and basic `7^q`-local sentences of quantifier rank at most `p`. -/
axiom exists_local_equivalent (α q k : ℕ) :
    ∃ p : ℕ, ∀ (L : Language.{u, v}) [L.IsRelational] [Finite (Σ l, L.Relations l)],
      (∀ l, α < l → IsEmpty (L.Relations l)) →
      ∀ (n : ℕ), n ≤ k → ∀ φ : L.Formula (Fin n), quantifierRank φ ≤ q →
        ∃ ψ : L.Formula (Fin n), FinitelyEquivalent.{u, v, z, 0} φ ψ ∧
          IsBooleanCombination (IsLocalConstituent (7 ^ q) p) ψ

end Lax185574.GaifmanLocality
end
