-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Max
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.List.OfFn
import Mathlib.Data.Real.Basic
import Mathlib.MeasureTheory.Function.Floor
import Mathlib.MeasureTheory.Integral.Bochner.SumMeasure
import Mathlib.Tactic
import Mathlib.Tactic.Positivity

-- Lax641446.DemandSlots
section
namespace Lax641446.DemandSlots
end Lax641446.DemandSlots
end

-- Lax641446.ScoreFunding
section
namespace Lax641446.ScoreFunding

open Lax641446.DemandSlots

noncomputable section

structure StageChoice where
  replacement : ℚ
  batch : ℕ
  slots : ℕ
  scale : ℚ
  noise : ℚ

structure Parameters where
  T : ℝ
  stages : ℕ
  modes : ℕ
  degree : ℕ
  p : ℝ
  least : ℝ
  e : ℝ
  Δ : ℝ
  T_pos : 0 < T
  stages_pos : 0 < stages
  modes_pos : 0 < modes
  p_pos : 0 < p
  p_one : p ≤ 1
  least_pos : 0 < least
  e_pos : 0 < e
  delta_pos : 0 < Δ

namespace Parameters

variable (P : Parameters)

def families (J : ℕ) : ℝ := 2*P.modes*2^J

def matchRate (J : ℕ) (S : StageChoice) : ℝ := S.replacement/P.families J

def marked (J : ℕ) (S : StageChoice) : ℝ := min P.p (P.Δ*P.matchRate J S)

end Parameters

end

end Lax641446.ScoreFunding
end
