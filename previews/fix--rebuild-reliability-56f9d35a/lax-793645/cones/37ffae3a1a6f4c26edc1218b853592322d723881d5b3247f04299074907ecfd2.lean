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

def pushforward {A B : Type*} [Fintype A] (μ : Weight A) (p : A → B) : Weight B :=
  fun c => mass μ (fun x => p x = c)

def inner {A : Type*} [Fintype A] (μ f g : Weight A) : ℝ :=
  expectation μ (fun x => f x * g x)

def project {A B : Type*} [Fintype A] (μ : Weight A) (p : A → B)
    (f : Weight A) : Weight A :=
  fun x => pushforward (fun y => μ y * f y) p (p x) / pushforward μ p (p x)

end

end Lax793645.FiniteProbability
end

-- Lax793645.ResidualRegularity
section
namespace Lax793645.ResidualRegularity

open FiniteProbability

axiom common_partition (R ε : ℝ) (hR : 0 ≤ R) (hε : 0 < ε) :
    ∃ bound : ℕ, ∀ (A I : Type) [Fintype A] [Fintype I]
      (α : Weight I) (μ : Weight A) (f : I → Weight A),
      Probability α → Probability μ → (∀ i x, |f i x| ≤ R) →
      ∃ k : ℕ, k ≤ bound ∧ ∃ p : A → Fin k,
        ∀ h : Weight A, (∀ x, |h x| ≤ 1) →
          expectation α (fun i => |inner μ (fun x => f i x - project μ p (f i) x) h|) ≤ ε

end Lax793645.ResidualRegularity
end
