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

def Subprobability {A : Type*} [Fintype A] (μ : Weight A) : Prop :=
  (∀ x, 0 ≤ μ x) ∧ ∑ x, μ x ≤ 1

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

def dominatedSupport {A : Type*} (x μ : Weight A) : Prop :=
  ∀ a, x a ≠ 0 → μ a ≠ 0

def bounded {A : Type*} (f : Weight A) : Prop := (∀ x, 0 ≤ f x) ∧ (∀ x, f x ≤ 1)

def l1 {A : Type*} [Fintype A] (x y : Weight A) : ℝ := ∑ a, |x a - y a|

def clip {A : Type*} (R : ℝ) (μ x : Weight A) : Weight A :=
  fun a => min (max (density μ x a) 0) R

def projectionError {A B : Type*} [Fintype A]
    (μ f g : Weight A) (p : A → B) : ℝ :=
  inner μ f g - inner μ (project μ p f) (project μ p g)

def tail {A : Type*} [Fintype A] (R : ℝ) (μ x : Weight A) : ℝ :=
  mass x (fun a => R ≤ density μ x a)

def cellError {A B : Type*} [Fintype A] [Fintype B]
    (μ : Weight A) (p : A → B) (f x : Weight A) : ℝ :=
  l1 (pushforward (fun a => μ a * f a) p) (pushforward x p)

end

end Lax793645.FiniteProbability
end

-- Lax793645.FiniteScores
section
namespace Lax793645.FiniteScores
end Lax793645.FiniteScores
end

-- Lax793645.OverlapTransfer
section
namespace Lax793645.OverlapTransfer
end Lax793645.OverlapTransfer
end

-- Lax793645.FiniteObstruction
section
namespace Lax793645.FiniteObstruction

noncomputable section

open FiniteProbability

def error {A C : Type} [Fintype A] [Fintype C]
    (μ : Weight A) (p : A → C) (R : ℝ) (f g x y : Weight A) : ℝ :=
  |projectionError μ (clip R μ x) (clip R μ y) p| +
    ((cellError μ p f x + tail R μ x) + (cellError μ p g y + tail R μ y))

axiom threshold_bound {I J O A C : Type}
    [Fintype I] [Fintype J] [Fintype O] [Fintype A] [Fintype C]
    (α : Weight I) (β : Weight J) (μ : Weight A)
    (hα : Probability α) (hβ : Probability β) (hμ : Probability μ)
    (usable : O → Prop) (p : O → A → C) (R δ ε a : ℝ)
    (hR : 0 ≤ R) (hδ : 0 ≤ δ) (hε : 0 ≤ ε) (ha : 0 < a)
    (f g x y : O → I × J → Weight A)
    (hf : ∀ o z, bounded (f o z)) (hg : ∀ o z, bounded (g o z))
    (hx : ∀ o z, Subprobability (x o z)) (hy : ∀ o z, Subprobability (y o z))
    (hxs : ∀ o z, dominatedSupport (x o z) μ)
    (hys : ∀ o z, dominatedSupport (y o z) μ)
    (hactual : ∀ o, usable o → expectation (product α β) (fun z =>
      inner μ (density μ (x o z)) (density μ (y o z))) ≤ δ)
    (herror : ∀ o, usable o → expectation (product α β) (fun z =>
      error μ (p o) R (f o z) (g o z) (x o z) (y o z)) ≤ ε) :
    mass (product α β) (fun z => ∃ o, usable o ∧ a ≤ inner μ (f o z) (g o z)) ≤
      (Fintype.card O : ℝ) * ((δ + ε) / a ^ 2)

end

end Lax793645.FiniteObstruction
end
