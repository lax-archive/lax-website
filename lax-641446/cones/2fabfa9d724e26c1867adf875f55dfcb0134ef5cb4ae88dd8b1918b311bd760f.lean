-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Tactic

-- Lax641446.FiniteWeights
section
namespace Lax641446.FiniteWeights

variable {ι : Type*} [Fintype ι]

def indicator (b : Bool) : ℝ := if b then 1 else 0

def disagree (b c : Bool) : ℝ := if b = c then 0 else 1

def total (w : ι → ℝ) : ℝ := ∑ i, w i

def mass (w : ι → ℝ) (h : ι → Bool) : ℝ := ∑ i, w i * indicator (h i)

def variance (w : ι → ℝ) (h : ι → Bool) : ℝ := mass w h * (1 - mass w h)

/-- The weight of a disagreement for two independent draws (not necessarily normalized). -/
def disagreement (w u : ι → ℝ) (h : ι → Bool) : ℝ :=
  ∑ i, w i * ∑ j, u j * disagree (h i) (h j)

axiom self_disagreement (w : ι → ℝ) (hw : total w = 1) (h : ι → Bool) :
    disagreement w w h = 2 * variance w h

end Lax641446.FiniteWeights
end
