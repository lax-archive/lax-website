-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Log.NegMulLog
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Max
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.List.OfFn
import Mathlib.Data.Real.Basic
import Mathlib.MeasureTheory.Function.Floor
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Integral.Bochner.SumMeasure
import Mathlib.Tactic
import Mathlib.Tactic.Positivity

-- Lax641446.ExteriorSelection
section
namespace Lax641446.ExteriorSelection
end Lax641446.ExteriorSelection
end

-- Lax641446.ConditionalComparisons
section
namespace Lax641446.ConditionalComparisons
end Lax641446.ConditionalComparisons
end

-- Lax641446.RareConjunction
section
namespace Lax641446.RareConjunction

open Lax641446.ExteriorSelection Lax641446.ConditionalComparisons

noncomputable section

def epsilon (p lower : ℝ) (t : ℕ) := min (p^t) (lower*p^t/(2*(t:ℝ)^2))

def budget {s k : ℕ} (weight : Fin s → ℝ) (left right : Fin k → Fin s) (A e rate u : ℝ) :=
  (∑ i, (e+rate)/(A*weight i)) + ∑ i, (e/weight (left i)+e/weight (right i)+u)/A

def envelope {s k : ℕ} (weight : Fin s → ℝ) (left right : Fin k → Fin s)
    (p w lower upper bound : ℝ) (t : ℕ) :=
  let J := t/2
  let L := Real.log (1/p)
  let u := 1/(t:ℝ)^2
  let rate := (upper/lower)*(1/Real.sqrt J)+u
  let loss := u+rate/w
  let ent := (L+Real.log (1+bound*(upper+1)))/J +
    ((2*L)*((t:ℝ)*p^t)+2*p^t)*((upper+1)/lower) +
    (u+2*L/t) + (1+Real.log (1/w))*(rate/w)
  budget weight left right (1/p) (loss+2*ent) rate u

axiom uniform {s k : ℕ} (weight : Fin s → ℝ) (left right : Fin k → Fin s)
    (p w lower upper bound ζ : ℝ) (hp : 0 < p) (hp1 : p < 1) (hl : 0 < lower) (tol : 0 < ζ) :
    ∃ t₀ ≥ 4, ∀ t ≥ t₀, 0 < epsilon p lower t ∧ envelope weight left right p w lower upper bound t < ζ

end

end Lax641446.RareConjunction
end
