-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.MvPolynomial.Degrees
import Mathlib.Algebra.MvPolynomial.PDeriv
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Computability.Partrec
import Mathlib.Computability.Primrec.Basic
import Mathlib.Data.Complex.Basic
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

def LocalGrowth (Z : ℕ → ℕ → ℕ) : Prop :=
  ∃ C : ℕ, ∀ n d, 1 ≤ n → 1 ≤ d →
    Z n d ≤ (d+1) ^ (universalDim n d ^ (C * universalDim n d ^ 2))

end Lax435692.Growth
end
