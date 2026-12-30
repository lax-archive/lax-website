-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Tactic

-- Lax641446.FiniteWeights
section
namespace Lax641446.FiniteWeights

variable {ι : Type*} [Fintype ι]

def indicator (b : Bool) : ℝ := if b then 1 else 0

def total (w : ι → ℝ) : ℝ := ∑ i, w i

def mass (w : ι → ℝ) (h : ι → Bool) : ℝ := ∑ i, w i * indicator (h i)

def variance (w : ι → ℝ) (h : ι → Bool) : ℝ := mass w h * (1 - mass w h)

axiom variance_domination {w u : ι → ℝ} {A : ℝ}
    (hw : ∀ i, 0 ≤ w i) (hu : ∀ i, 0 ≤ u i)
    (hw₁ : total w = 1) (hu₁ : total u = 1) (hA : 0 ≤ A)
    (hdom : ∀ i, w i ≤ A * u i) (h : ι → Bool) :
    variance w h ≤ A ^ 2 * variance u h

end Lax641446.FiniteWeights
end
