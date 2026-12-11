-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Real.Basic

-- Lax793645.FiniteProbability
section
namespace Lax793645.FiniteProbability

noncomputable section

open scoped BigOperators

abbrev Weight (A : Type*) := A → ℝ

def indicator (P : Prop) : ℝ := @ite ℝ P (Classical.propDecidable _) 1 0

def expectation {A : Type*} [Fintype A] (μ f : Weight A) : ℝ := ∑ x, μ x * f x

def mass {A : Type*} [Fintype A] (μ : Weight A) (P : A → Prop) : ℝ :=
  expectation μ (fun x => indicator (P x))

def Probability {A : Type*} [Fintype A] (μ : Weight A) : Prop :=
  (∀ x, 0 ≤ μ x) ∧ ∑ x, μ x = 1

def product {A B : Type*} (μ : Weight A) (ν : Weight B) : Weight (A × B) :=
  fun x => μ x.1 * ν x.2

end

end Lax793645.FiniteProbability
end

-- Lax793645.FiniteScores
section
namespace Lax793645.FiniteScores

open FiniteProbability

axiom squared_score_probability {I J O : Type} [Fintype I] [Fintype J] [Fintype O]
    (α : Weight I) (β : Weight J) (hα : Probability α) (hβ : Probability β)
    (usable : O → Prop) (score error : O → I × J → ℝ) (δ a : ℝ)
    (hδ : 0 ≤ δ) (ha : 0 < a)
    (hm : ∀ o, usable o → ∀ z, score o z ^ 2 ≤ error o z)
    (he : ∀ o, usable o → expectation (product α β) (error o) ≤ δ) :
    mass (product α β) (fun z => ∃ o, usable o ∧ a ≤ score o z) ≤
      (Fintype.card O : ℝ) * (δ / a ^ 2)

end Lax793645.FiniteScores
end
