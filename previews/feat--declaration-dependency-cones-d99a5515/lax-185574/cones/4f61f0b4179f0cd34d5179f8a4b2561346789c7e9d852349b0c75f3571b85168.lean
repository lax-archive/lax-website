-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Walk.Basic
import Mathlib.Logic.Equiv.Fin.Basic
import Mathlib.ModelTheory.Basic
import Mathlib.ModelTheory.Satisfiability

-- Lax185574.GaifmanGraph
section
namespace Lax185574.GaifmanGraph

open FirstOrder FirstOrder.Language

universe u v z

variable {L : Language.{u, v}} {V : Type z} [L.Structure V]

variable (L) in
/-- The Gaifman graph: distinct elements are adjacent if they occur
together in a tuple of some relation. -/
def gaifmanGraph : SimpleGraph V :=
  SimpleGraph.fromRel fun a b =>
    ∃ (l : ℕ) (R : L.Relations l) (x : Fin l → V),
      Structure.RelMap R x ∧ a ∈ Set.range x ∧ b ∈ Set.range x

/-- The vertices `u` and `v` of the graph `G` are within distance `d`:
some walk from `u` to `v` has length at most `d`. -/
def WithinDist {W : Type*} (G : SimpleGraph W) (d : ℕ) (u v : W) : Prop :=
  ∃ p : G.Walk u v, p.length ≤ d

variable (L) in
/-- `Ball^A_r(ā)`: the elements within distance `r` of some entry of the
tuple `a` in the Gaifman graph. -/
def ball (r : ℕ) {k : ℕ} (a : Fin k → V) : Set V :=
  {b | ∃ i, WithinDist (gaifmanGraph L (V := V)) r (a i) b}

/-- The induced substructure `A[B]` of a relational structure: the
relations of `A`, restricted to `B`. -/
@[implicit_reducible]
def induced [L.IsRelational] (B : Set V) : L.Structure B where
  funMap f := isEmptyElim f
  RelMap R x := Structure.RelMap R (fun i => (x i : V))

end Lax185574.GaifmanGraph
end

-- Lax185574.LocalFormulas
section
namespace Lax185574.LocalFormulas

open FirstOrder FirstOrder.Language

universe u v w a

variable {L : Language.{u, v}}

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

end Lax185574.LocalFormulas
end

-- Lax185574.LocalSubstructure
section
namespace Lax185574.LocalSubstructure

open FirstOrder FirstOrder.Language

open Lax185574.GaifmanGraph Lax185574.LocalFormulas

universe u v z

/-- **Local formulas and substructures.** An `r`-local formula holds of
a tuple in a structure `A` if and only if it holds of the tuple in every
induced substructure `A[B]` with `B ⊇ Ball^A_r(ā)`. -/
axiom realize_iff_realize_induced (L : Language.{u, v}) [L.IsRelational]
    [Finite (Σ l, L.Relations l)] (r k : ℕ) (φ : L.Formula (Fin k)) (hφ : IsLocal r φ)
    (V : Type z) [L.Structure V] (B : Set V) (a : Fin k → B) :
    ball L r (Subtype.val ∘ a) ⊆ B →
      (φ.Realize (Subtype.val ∘ a) ↔ @Formula.Realize L B (induced B) _ φ a)

end Lax185574.LocalSubstructure
end
