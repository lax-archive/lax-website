-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Tactic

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

-- Lax552819.Reweight
section
namespace Lax552819.Reweight

open ObservationEntropy

variable {I Ω : Type} [DecidableEq I] [Fintype Ω]

noncomputable def gain (P : Experiment I Ω) (j : I) (A B : Finset I) : ℝ :=
  (entropy P (insert j A) - entropy P A) - (entropy P (insert j B) - entropy P B)

end Lax552819.Reweight
end
