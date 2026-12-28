-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.MvPolynomial.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Base
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.Finset.Sort
import Mathlib.LinearAlgebra.Matrix.Notation
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.NumberTheory.PrimeCounting
import Mathlib.Probability.Independence.Basic
import Mathlib.Tactic.DeriveFintype

-- Lax350013.StructuredPrograms
section
namespace Lax350013.StructuredPrograms
end Lax350013.StructuredPrograms
end

-- Lax350013.ProcedureContracts
section
namespace Lax350013.ProcedureContracts
end Lax350013.ProcedureContracts
end

-- Lax350013.CallableProblems
section
namespace Lax350013.CallableProblems
end Lax350013.CallableProblems
end

-- Lax350013.CallableAlgorithms
section
namespace Lax350013.CallableAlgorithms

open Finset

open Lax350013.StructuredPrograms

open Lax350013.ProcedureContracts

open Lax350013.CallableProblems

open Filter Asymptotics

/-- Proof of Theorem 19, by Theorem 5: "Let D be the largest power of four with D ≤
n^{1/18}". -/
noncomputable def paramD₅ (n : ℕ) : ℕ := 4 ^ Nat.log 4 ⌊(n : ℝ) ^ (1 / 18 : ℝ)⌋₊

/-- The bound of the general case of Corollary 15: `(n² + w √D) log² D / D^{1/18}`. -/
noncomputable abbrev splitBound (n D w : ℕ) : ℝ :=
  ((n : ℝ) ^ 2 + (w : ℝ) * Real.sqrt D) * Real.log D ^ 2 / (D : ℝ) ^ (1 / 18 : ℝ)

namespace Closure

end Closure

namespace Claim

end Claim

end Lax350013.CallableAlgorithms
end
