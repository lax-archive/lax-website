-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finset.Powerset
import Mathlib.MeasureTheory.Constructions.Pi
import Mathlib.MeasureTheory.Integral.Prod

-- Lax641446.ScoreMarginals
section
namespace Lax641446.ScoreMarginals

open MeasureTheory

noncomputable section

variable {ι : Type} [Fintype ι] [DecidableEq ι] {X : ι → Type} [∀ i, MeasurableSpace (X i)]

variable (μ : (i : ι) → Measure (X i))

def splice (s : Finset ι) (x y : (i : ι) → X i) (i : ι) : X i := if i ∈ s then x i else y i

def reveal (s : Finset ι) (f : ((i : ι) → X i) → ℝ) (x : (i : ι) → X i) :=
  ∫ y, f (splice s x y) ∂Measure.pi μ

def component (f : ((i : ι) → X i) → ℝ) (s : Finset ι) (x : (i : ι) → X i) : ℝ :=
  reveal μ s f x - ∑ t : ↥(s.powerset.erase s), component f t.val x
termination_by s.card
decreasing_by
  apply Finset.card_lt_card
  exact Finset.ssubset_iff_subset_ne.mpr ⟨Finset.mem_powerset.mp (Finset.mem_erase.mp t.property).2,
    (Finset.mem_erase.mp t.property).1⟩

axiom energy [∀ i, IsProbabilityMeasure (μ i)] (s : Finset ι) (f : ((i : ι) → X i) → ℝ) (mf : Measurable f)
    (C : ℝ) (cap : ∀ x, |f x| ≤ C) :
    (∫ x, (reveal μ s f x)^2 ∂Measure.pi μ) =
      ∑ t ∈ s.powerset, ∫ x, (component μ f t x)^2 ∂Measure.pi μ

end

end Lax641446.ScoreMarginals
end
