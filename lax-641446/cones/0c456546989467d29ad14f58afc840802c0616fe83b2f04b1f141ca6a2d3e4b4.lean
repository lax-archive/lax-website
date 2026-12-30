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

def lagrangeWeight (a b c d : K) := ((a-b)*(a-c)*(a-d))⁻¹

def maskRatio (a b c d : K) := (b-c)/(a-c) * ((b-d)/(a-d))

axiom weight_ratio [CharP K 2] {a b c d : K}
    (hab : a ≠ b) (hac : a ≠ c) (had : a ≠ d) :
    lagrangeWeight a b c d / lagrangeWeight b a c d = maskRatio a b c d

variable {A : Type} [Group A] [Fintype A]

end

end Lax641446.MaskMixing
end
