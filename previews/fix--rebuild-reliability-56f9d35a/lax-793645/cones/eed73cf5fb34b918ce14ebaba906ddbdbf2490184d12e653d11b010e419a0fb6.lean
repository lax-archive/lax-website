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

end

end Lax793645.FiniteProbability
end

-- Lax793645.FiniteScores
section
namespace Lax793645.FiniteScores

open FiniteProbability

axiom large_score_probability {X O : Type} [Fintype X] [Fintype O]
    (μ : Weight X) (hμ : Probability μ) (usable : O → Prop)
    (score : O → X → ℝ) (ε a : ℝ) (hε : 0 ≤ ε) (ha : 0 < a)
    (hn : ∀ o, usable o → ∀ x, 0 ≤ score o x)
    (he : ∀ o, usable o → expectation μ (score o) ≤ ε) :
    mass μ (fun x => ∃ o, usable o ∧ a ≤ score o x) ≤
      (Fintype.card O : ℝ) * (ε / a)

end Lax793645.FiniteScores
end
