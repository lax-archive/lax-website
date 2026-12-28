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

end Lax552819.ObservationEntropy
end
