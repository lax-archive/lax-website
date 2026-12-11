-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Field.ZMod
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.ZMod.Basic
import Mathlib.LinearAlgebra.Matrix.BilinearForm
import Mathlib.LinearAlgebra.Matrix.Rank

-- Lax342547.CollisionExponents
section
namespace Lax342547.CollisionExponents

axiom scalar_agreement_power (s : ℕ) :
    1 / (2 : ℝ)^(s+1) = (2 : ℝ)^(-((s : ℝ)+1))

end Lax342547.CollisionExponents
end
