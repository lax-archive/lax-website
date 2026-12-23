-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Finprod
import Mathlib.Data.Fintype.Defs

-- Lax382186.Interpretations
section
namespace Lax382186.Interpretations

/-- A finite relational vocabulary. -/
structure Vocabulary where
  /-- The relation symbols. -/
  Sym : Type
  /-- There are finitely many relation symbols. -/
  [fintype : Fintype Sym]
  /-- The arity of each relation symbol. -/
  arity : Sym → ℕ
  /-- Every relation symbol has positive arity. -/
  arity_pos : ∀ R, 0 < arity R

/-- A literal over `A`: a positive (`sign = true`) or negated
(`sign = false`) fact `R a₁ … aₖ`. -/
structure Literal (τ : Vocabulary) (A : Type) where
  /-- `true` for `R ā`, `false` for `¬R ā`. -/
  sign : Bool
  /-- The relation symbol. -/
  rel : τ.Sym
  /-- The arguments. -/
  args : Fin (τ.arity rel) → A

/-- An `S`-interpretation of `τ`: a non-empty finite universe `A` and an
annotation of every literal over `A`. -/
structure Interpretation (S : Type) [CommSemiring S] (τ : Vocabulary) where
  /-- The universe. -/
  A : Type
  /-- The universe is finite. -/
  [finite : Finite A]
  /-- The universe is non-empty. -/
  [nonempty : Nonempty A]
  /-- The annotation of each literal. -/
  π : Literal τ A → S

attribute [instance] Interpretation.finite Interpretation.nonempty

namespace Interpretation

variable {S : Type} [CommSemiring S] {τ : Vocabulary}

end Interpretation

/-- Formulas of full first-order logic over `τ` with literals, equality and
disequality, in the variables `x₀, x₁, …`. -/
inductive Formula (τ : Vocabulary) : Type
  /-- The literal `R xᵢ₁ … xᵢₖ` (`sign = true`) or `¬R xᵢ₁ … xᵢₖ`
  (`sign = false`). -/
  | lit (sign : Bool) (R : τ.Sym) (xs : Fin (τ.arity R) → ℕ) : Formula τ
  /-- The equality atom `xᵢ = xⱼ`. -/
  | eq (i j : ℕ) : Formula τ
  /-- The disequality atom `xᵢ ≠ xⱼ`. -/
  | ne (i j : ℕ) : Formula τ
  /-- Conjunction. -/
  | and (φ ψ : Formula τ) : Formula τ
  /-- Disjunction. -/
  | or (φ ψ : Formula τ) : Formula τ
  /-- Existential quantification `∃ xᵢ φ`. -/
  | ex (i : ℕ) (φ : Formula τ) : Formula τ
  /-- Universal quantification `∀ xᵢ φ`. -/
  | all (i : ℕ) (φ : Formula τ) : Formula τ

namespace Formula

variable {τ : Vocabulary}

/-- The free variables. -/
def freeVars : Formula τ → Finset ℕ
  | lit _ _ xs => Finset.univ.image xs
  | eq i j | ne i j => {i, j}
  | and φ ψ | or φ ψ => freeVars φ ∪ freeVars ψ
  | ex i φ | all i φ => (freeVars φ).erase i

/-- A sentence has no free variables. -/
def IsSentence (φ : Formula τ) : Prop :=
  φ.freeVars = ∅

end Formula

end Lax382186.Interpretations
end
