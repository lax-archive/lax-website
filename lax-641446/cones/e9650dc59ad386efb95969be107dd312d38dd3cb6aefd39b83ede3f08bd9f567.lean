-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.BigOperators.Expect
import Mathlib.Tactic

-- Lax641446.FiniteWeights
section
namespace Lax641446.FiniteWeights
end Lax641446.FiniteWeights
end

-- Lax641446.SignedRectangles
section
namespace Lax641446.SignedRectangles

open Lax641446.FiniteWeights

open scoped BigOperators

noncomputable section

variable {b : ℕ}

def pair (f : Fin b → Fin b → ℝ) : ℝ := 𝔼 i, 𝔼 j, f i j

def classMass (a : Fin b → Bool) (s : Bool) : ℝ := 𝔼 i, if a i = s then 1 else 0

end

end Lax641446.SignedRectangles
end
