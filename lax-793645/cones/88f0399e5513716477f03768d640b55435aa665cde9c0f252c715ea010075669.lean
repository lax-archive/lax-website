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

def pushforward {A B : Type*} [Fintype A] (μ : Weight A) (p : A → B) : Weight B :=
  fun c => mass μ (fun x => p x = c)

def project {A B : Type*} [Fintype A] (μ : Weight A) (p : A → B)
    (f : Weight A) : Weight A :=
  fun x => pushforward (fun y => μ y * f y) p (p x) / pushforward μ p (p x)

end

end Lax793645.FiniteProbability
end
