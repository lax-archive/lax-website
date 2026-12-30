-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Max
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.List.OfFn
import Mathlib.Data.Real.Basic
import Mathlib.MeasureTheory.Constructions.Pi
import Mathlib.MeasureTheory.Function.Floor
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Integral.Bochner.SumMeasure
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.Tactic
import Mathlib.Tactic.Positivity

-- Lax641446.EntropyRounding
section
namespace Lax641446.EntropyRounding
end Lax641446.EntropyRounding
end

-- Lax641446.ScoreFreezing
section
namespace Lax641446.ScoreFreezing
end Lax641446.ScoreFreezing
end

-- Lax641446.ScoreMarginals
section
namespace Lax641446.ScoreMarginals
end Lax641446.ScoreMarginals
end

-- Lax641446.ScoreNoiseSpectrum
section
namespace Lax641446.ScoreNoiseSpectrum
end Lax641446.ScoreNoiseSpectrum
end

-- Lax641446.ScoreCapture
section
namespace Lax641446.ScoreCapture

open MeasureTheory Lax641446.ScoreFreezing Lax641446.ScoreMarginals Lax641446.ScoreNoiseSpectrum

open Lax641446.EntropyRounding

open scoped Classical

noncomputable section

variable {M : ℕ}

abbrev Slot (h : Fin M → ℕ) := (j : Fin M) × Fin (2*h j)

abbrev Coord (h : Fin M → ℕ) := Slot h × Bool

variable {h : Fin M → ℕ}

def present (F : Finset (Slot h)) (i : Slot h) : Finset (Coord h) :=
  insert (i,false) (Finset.univ.filter (fun c => c.1 ∈ F))

def both (F : Finset (Slot h)) (i : Slot h) := insert (i,true) (present F i)

def hit (F : Finset (Slot h)) (i : Slot h) (s : Finset (Coord h)) : Prop :=
  s ⊆ both F i ∧ ¬ s ⊆ present F i

variable {X : Coord h → Type} [∀ i, MeasurableSpace (X i)] (μ : (i : Coord h) → Measure (X i))

end

end Lax641446.ScoreCapture
end
