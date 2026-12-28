-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Tactic
import Mathlib.Topology.UnitInterval

-- Lax552819.ObservationEntropy
section
namespace Lax552819.ObservationEntropy

open scoped Classical

variable {I Ω : Type} [Fintype Ω]

structure Experiment (I Ω : Type) [Fintype Ω] where
  prob : Ω → ℝ
  pos : ∀ x, 0 < prob x
  total : ∑ x, prob x = 1
  read : I → Ω → ℕ

def Agree (E : Experiment I Ω) (A : Finset I) (x y : Ω) : Prop :=
  ∀ i ∈ A, E.read i x = E.read i y

noncomputable def mass (E : Experiment I Ω) (A : Finset I) (x : Ω) : ℝ :=
  ∑ y ∈ Finset.univ.filter (Agree E A x), E.prob y

noncomputable def entropy (E : Experiment I Ω) (A : Finset I) : ℝ :=
  -(∑ x, E.prob x * Real.log (mass E A x))

end Lax552819.ObservationEntropy
end

-- Lax552819.ScorePath
section
namespace Lax552819.ScorePath

open ObservationEntropy

/-- The fixed part of an outcome's probability accounts for the uniform
auxiliary strings. Each of the remaining factors is affine in $t$. -/
def Interpolated (score : unitInterval → ℝ) : Prop :=
  ∃ (I Ω : Type) (_ : DecidableEq I) (_ : Fintype Ω)
    (P : unitInterval → Experiment I Ω) (n : ℕ) (w : Ω → ℝ)
    (left right : Ω → Fin n → ℝ) (A : Finset I) (j : I) (scale : ℝ),
    (∀ t, (P t).read = (P 0).read) ∧
    (∀ t x, (P t).prob x = w x * ∏ i, ((1-(t:ℝ)) * left x i + (t:ℝ) * right x i)) ∧
    ∀ t, score t = (entropy (P t) (insert j A) - entropy (P t) A) / scale

axiom continuous (score : unitInterval → ℝ) (h : Interpolated score) : Continuous score

end Lax552819.ScorePath
end
