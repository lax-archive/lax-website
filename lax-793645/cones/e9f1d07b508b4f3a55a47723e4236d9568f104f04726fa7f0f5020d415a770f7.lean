-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.Log.Basic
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

end

end Lax793645.FiniteProbability
end

-- Lax793645.MidpointEntropy
section
namespace Lax793645.MidpointEntropy

noncomputable section

open FiniteProbability

open scoped BigOperators

def potential {A : Type*} [Fintype A] (ρ : Weight A) : ℝ := ∑ x, ρ x * Real.log (ρ x)

def midpoint {A : Type*} (ρ σ : Weight A) : Weight A := fun x => (ρ x + σ x) * 2⁻¹

axiom progress {A : Type*} [Fintype A] (ρ σ : Weight A)
    (hρ : ∀ x, 0 ≤ ρ x) (hσ : ∀ x, 0 ≤ σ x)
    (D : A → Prop) (hD : ∀ x, D x → σ x = 0)
    (hmin : potential ρ ≤ potential (midpoint ρ σ)) :
    mass ρ D * Real.log 2 ≤ potential σ - potential ρ

end

end Lax793645.MidpointEntropy
end
