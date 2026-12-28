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

structure Rank (I : Type) [DecidableEq I] (H : Finset I → ℝ) : Prop where
  mono : Monotone H
  submod : ∀ A B, H (A ∪ B) + H (A ∩ B) ≤ H A + H B

end Lax552819.ObservationEntropy
end
