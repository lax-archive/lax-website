-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Walk.Basic
import Mathlib.Logic.Equiv.Fin.Basic
import Mathlib.ModelTheory.Basic
import Mathlib.ModelTheory.Satisfiability

-- Lax185574.GaifmanGraph
section
namespace Lax185574
end Lax185574

namespace Lax185574.GaifmanGraph
end Lax185574.GaifmanGraph
end

-- Lax185574.LocalFormulas
section
namespace Lax185574.LocalFormulas.IsLocal
end Lax185574.LocalFormulas.IsLocal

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
/-- The sentence `∃x₁, …, x_m (⋀_{i < j} dist(xᵢ, xⱼ) > 2r' ∧ ⋀_i φ(xᵢ))`. -/
noncomputable def basicLocalSentence [Finite (Σ l, L.Relations l)] (r' m : ℕ)
    (φ : L.Formula (Fin 1)) : L.Sentence :=
  BoundedFormula.exs
    ((BoundedFormula.iInf fun p : {p : Fin m × Fin m // p.1 < p.2} =>
        ∼(instantiate (distFormula L (2 * r'))
          ![Term.var (Sum.inr p.1.1), Term.var (Sum.inr p.1.2)])) ⊓
      BoundedFormula.iInf fun i : Fin m => instantiate φ ![Term.var (Sum.inr i)])

end Lax185574.LocalFormulas
end
