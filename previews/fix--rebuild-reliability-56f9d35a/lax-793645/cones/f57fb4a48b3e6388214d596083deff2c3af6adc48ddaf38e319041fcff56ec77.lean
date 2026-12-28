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

def pushforward {A B : Type*} [Fintype A] (μ : Weight A) (p : A → B) : Weight B :=
  fun c => mass μ (fun x => p x = c)

def inner {A : Type*} [Fintype A] (μ f g : Weight A) : ℝ :=
  expectation μ (fun x => f x * g x)

def project {A B : Type*} [Fintype A] (μ : Weight A) (p : A → B)
    (f : Weight A) : Weight A :=
  fun x => pushforward (fun y => μ y * f y) p (p x) / pushforward μ p (p x)

def density {A : Type*} (μ x : Weight A) : Weight A := fun a => x a / μ a

def l1 {A : Type*} [Fintype A] (x y : Weight A) : ℝ := ∑ a, |x a - y a|

def clip {A : Type*} (R : ℝ) (μ x : Weight A) : Weight A :=
  fun a => min (max (density μ x a) 0) R

def projectionError {A B : Type*} [Fintype A]
    (μ f g : Weight A) (p : A → B) : ℝ :=
  inner μ f g - inner μ (project μ p f) (project μ p g)

def HasNet {A : Type*} [Fintype A] (P : Weight A → Prop) (r : ℕ) (ε : ℝ) : Prop :=
  ∃ t : ℕ, t ≤ r ∧ ∃ f : Fin t → Weight A, ∀ x, P x → ∃ i, l1 x (f i) ≤ ε

end

end Lax793645.FiniteProbability
end

-- Lax793645.AdaptivePartitions
section
namespace Lax793645.AdaptivePartitions

open FiniteProbability

axiom common_partition (R ε : ℝ) (hR : 0 < R) (hε : 0 < ε) :
    ∃ δ : ℝ, 0 < δ ∧ ∀ r : ℕ, ∃ bound : ℕ,
      ∀ (I J A : Type) [Fintype I] [Fintype J] [Fintype A]
        (α : Weight I) (β : Weight J) (μ : Weight A),
        Probability α → Probability β → Probability μ →
        ∀ (P : I → Weight A → Prop) (Q : J → Weight A → Prop),
          (∀ i, HasNet (P i) r δ) → (∀ j, HasNet (Q j) r δ) →
          ∃ k : ℕ, k ≤ bound ∧ ∃ p : A → Fin k,
            ∀ f g : I × J → Weight A,
              (∀ z, P z.1 (f z)) → (∀ z, Q z.2 (g z)) →
              expectation (product α β) (fun z =>
                |projectionError μ (clip R μ (f z)) (clip R μ (g z)) p|) ≤ ε

end Lax793645.AdaptivePartitions
end
