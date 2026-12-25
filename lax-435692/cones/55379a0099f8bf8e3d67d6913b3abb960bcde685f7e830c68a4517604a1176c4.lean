-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.MvPolynomial.Degrees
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

-- Lax435692.IdealChain
section
namespace Lax435692.IdealChain
end Lax435692.IdealChain
end

-- Lax435692.Derivatives
section
namespace Lax435692.Derivatives
end Lax435692.Derivatives
end

-- Lax435692.LieDerivative
section
namespace Lax435692.LieDerivative
end Lax435692.LieDerivative
end

-- Lax435692.Universal
section
namespace Lax435692.Universal
end Lax435692.Universal
end

-- Lax435692.CoefficientBounds
section
namespace Lax435692.CoefficientBounds
end Lax435692.CoefficientBounds
end

-- Lax435692.Dimension
section
namespace Lax435692.Dimension
end Lax435692.Dimension
end

-- Lax435692.Growth
section
namespace Lax435692.Growth

open Dimension Derivatives LieDerivative IdealChain

def universalDim (n d : ℕ) := (n+1) * (1 + Nat.choose (n+1+d) d)

end Lax435692.Growth
end

-- Lax435692.EffectiveUniversal
section
namespace Lax435692.EffectiveUniversal

open Growth CoefficientBounds Universal

def extendedDim (n d : ℕ) := universalDim n d + 2

def order (L : ℕ → ℕ → ℕ) (n d : ℕ) := L (extendedDim n d) (d+1)

end Lax435692.EffectiveUniversal
end
