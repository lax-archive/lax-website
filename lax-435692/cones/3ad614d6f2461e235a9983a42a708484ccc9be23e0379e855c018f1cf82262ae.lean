-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.MvPolynomial.Degrees
import Mathlib.Algebra.MvPolynomial.Monad
import Mathlib.Algebra.MvPolynomial.PDeriv
import Mathlib.Analysis.Analytic.Order
import Mathlib.Analysis.Calculus.LocalExtr.Rolle
import Mathlib.Analysis.Complex.Basic
import Mathlib.Analysis.Convex.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Computability.Partrec
import Mathlib.Computability.Primrec.Basic
import Mathlib.Data.Complex.Basic
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Finsupp.Weight
import Mathlib.Data.List.Sort
import Mathlib.RingTheory.Ideal.Colon
import Mathlib.RingTheory.Ideal.IsPrimary
import Mathlib.RingTheory.Ideal.Operations
import Mathlib.RingTheory.KrullDimension.Field
import Mathlib.RingTheory.KrullDimension.Polynomial
import Mathlib.RingTheory.Length
import Mathlib.RingTheory.Localization.AtPrime.Basic
import Mathlib.RingTheory.Noetherian.Defs
import Mathlib.RingTheory.Polynomial.Basic
import Mathlib.Tactic.Ring

-- Lax435692.Trajectory
section
namespace Lax435692.Trajectory
end Lax435692.Trajectory
end

-- Lax435692.Universal
section
namespace Lax435692.Universal
end Lax435692.Universal
end

-- Lax435692.Growth
section
namespace Lax435692.Growth
end Lax435692.Growth
end

-- Lax435692.PolynomialBox
section
namespace Lax435692.PolynomialBox
end Lax435692.PolynomialBox
end

-- Lax435692.ComplexReduction
section
namespace Lax435692.ComplexReduction

open Growth Trajectory Metric Universal PolynomialBox

noncomputable def width (R : ℝ) := 2 * max 1 R

noncomputable def scale (H d : ℕ) (R : ℝ) := (H:ℝ) * (width R)^d

noncomputable def radius (H d : ℕ) (R : ℝ) := 1 / (8 * scale H d R)

end Lax435692.ComplexReduction
end
