-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Field.ZMod
import Mathlib.Analysis.SpecialFunctions.Pow.NNReal
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Finset.Union
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.ZMod.Basic
import Mathlib.LinearAlgebra.Matrix.BilinearForm
import Mathlib.LinearAlgebra.Matrix.Rank
import Mathlib.Probability.ProbabilityMassFunction.Constructions

-- Lax342547.CollisionCosts
section
namespace Lax342547.CollisionCosts

axiom restriction_exponential_lower (k η N mass restricted original : ℝ)
    (hmass : (2:ℝ)^(-η*N) ≤ mass)
    (hrestricted : (2:ℝ)^(-((k+1/50+η)*N)-1) ≤ restricted)
    (hrecovery : mass^2*restricted ≤ original) :
    (2:ℝ)^(-((k+1/50+3*η)*N)-1) ≤ original

end Lax342547.CollisionCosts
end
