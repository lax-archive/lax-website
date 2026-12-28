-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Finprod
import Mathlib.Algebra.BigOperators.Group.Multiset.Basic
import Mathlib.Algebra.Ring.Defs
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

/-- Isomorphic: some bijection of the universes preserves the annotations of
all literals. -/
def Isomorphic (I J : Interpretation S τ) : Prop :=
  ∃ g : I.A ≃ J.A, ∀ L : Literal τ I.A,
    J.π ⟨L.sign, L.rel, g ∘ L.args⟩ = I.π L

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

open Classical in
/-- The semiring semantics `π⟦φ⟧` of `φ` in the interpretation `I` under the
assignment `a`. -/
noncomputable def eval {S : Type} [CommSemiring S] (I : Interpretation S τ) :
    Formula τ → (ℕ → I.A) → S
  | lit sign R xs, a => I.π ⟨sign, R, a ∘ xs⟩
  | eq i j, a => if a i = a j then 1 else 0
  | ne i j, a => if a i = a j then 0 else 1
  | and φ ψ, a => eval I φ a * eval I ψ a
  | or φ ψ, a => eval I φ a + eval I ψ a
  | ex i φ, a => ∑ᶠ v : I.A, eval I φ (Function.update a i v)
  | all i φ, a => ∏ᶠ v : I.A, eval I φ (Function.update a i v)

/-- The free variables. -/
def freeVars : Formula τ → Finset ℕ
  | lit _ _ xs => Finset.univ.image xs
  | eq i j | ne i j => {i, j}
  | and φ ψ | or φ ψ => freeVars φ ∪ freeVars ψ
  | ex i φ | all i φ => (freeVars φ).erase i

/-- A sentence has no free variables. -/
def IsSentence (φ : Formula τ) : Prop :=
  φ.freeVars = ∅

/-- The value of a sentence (at an arbitrary assignment, on which it does
not depend). -/
noncomputable def value {S : Type} [CommSemiring S] (I : Interpretation S τ)
    (φ : Formula τ) : S :=
  φ.eval I fun _ => Classical.arbitrary I.A

end Formula

/-- `I ≡ J`: every sentence of full first-order logic has the same value in
`I` and `J`. -/
def Equivalent {S : Type} [CommSemiring S] {τ : Vocabulary}
    (I J : Interpretation S τ) : Prop :=
  ∀ φ : Formula τ, φ.IsSentence → φ.value I = φ.value J

end Lax382186.Interpretations
end

-- Lax382186.SemiringProperties
section
namespace Lax382186.SemiringProperties

variable (S : Type) [CommSemiring S]

/-- The additive monoid of `S` is cancellative. -/
def Cancellative : Prop :=
  ∀ a b c : S, a + c = b + c → a = b

/-- The additive monoid of `S` is torsion-free. -/
def TorsionFree : Prop :=
  ∀ (n : ℕ) (a b : S), 0 < n → n • a = n • b → a = b

/-- The multiset power sum property: any two distinct finite multisets of
elements of `S` differ in the sum of their `k`-th powers for some `k`. -/
def MultisetPowerSumProperty : Prop :=
  ∀ A B : Multiset S, A ≠ B → ∃ k : ℕ, (A.map (· ^ k)).sum ≠ (B.map (· ^ k)).sum

end Lax382186.SemiringProperties
end

-- Lax382186.InterpretationsIsomorphism
section
namespace Lax382186.InterpretationsIsomorphism

open Lax382186.Interpretations Lax382186.SemiringProperties

/-- Theorem D.3. -/
axiom powerSumProperty_iff {S : Type} [CommSemiring S] [Nontrivial S]
    (hc : Cancellative S) (ht : TorsionFree S) (τ : Vocabulary) (hτ : Nonempty τ.Sym) :
    MultisetPowerSumProperty S ↔
      ∀ (I J : Interpretation S τ), I.ModelDefining → J.ModelDefining →
        (Equivalent I J ↔ I.Isomorphic J)

end Lax382186.InterpretationsIsomorphism
end
