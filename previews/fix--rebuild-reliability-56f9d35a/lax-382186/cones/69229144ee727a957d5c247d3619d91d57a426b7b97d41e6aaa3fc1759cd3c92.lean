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

/-- The complementary literal: `¬L` for `L`, and `L` for `¬L`. -/
def Literal.complement {τ : Vocabulary} {A : Type} (L : Literal τ A) : Literal τ A :=
  { L with sign := !L.sign }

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

/-- Model-defining: of two complementary literals, exactly one is annotated
with `0`. -/
def ModelDefining (I : Interpretation S τ) : Prop :=
  ∀ L : Literal τ I.A, (I.π L = 0 ↔ I.π L.complement ≠ 0)

end Interpretation

namespace Formula

variable {τ : Vocabulary}

end Formula

end Lax382186.Interpretations
end
