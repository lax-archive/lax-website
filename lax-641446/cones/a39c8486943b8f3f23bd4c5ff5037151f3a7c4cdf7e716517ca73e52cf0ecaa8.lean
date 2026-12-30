-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Field
import Mathlib.Algebra.CharP.Two
import Mathlib.Data.Real.Basic

-- Lax641446.MaskMixing
section
namespace Lax641446.MaskMixing

noncomputable section

open scoped Classical

variable {K : Type} [Field K]

variable {A : Type} [Group A] [Fintype A]

def maskAverage (u v : A) (g : A → ℝ) (m : A) : ℝ :=
  (∑ t ∈ (Finset.univ.erase u).erase v, g (m*t)) / ((Fintype.card A : ℝ)-2)

axiom squared_norm (u v : A) (huv : u ≠ v) (g : A → ℝ) (centered : ∑ m, g m = 0) :
    ∑ m, maskAverage u v g m ^ 2 ≤ (2 / ((Fintype.card A : ℝ)-2))^2 * ∑ m, g m ^ 2

end

end Lax641446.MaskMixing
end
