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

def maskRatio (a b c d : K) := (b-c)/(a-c) * ((b-d)/(a-d))

axiom ratio_bijection {a b c : K} (hab : a ≠ b) (hac : a ≠ c) (hbc : b ≠ c) :
    let k := (b-c)/(a-c)
    k ≠ 0 ∧ k ≠ k^2 ∧ Set.BijOn (maskRatio a b c) {d | d ≠ a ∧ d ≠ b ∧ d ≠ c}
      {t | t ≠ 0 ∧ t ≠ k ∧ t ≠ k^2}

variable {A : Type} [Group A] [Fintype A]

end

end Lax641446.MaskMixing
end
