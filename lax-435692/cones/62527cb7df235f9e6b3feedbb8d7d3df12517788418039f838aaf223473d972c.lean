-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.MvPolynomial.Degrees
import Mathlib.Algebra.MvPolynomial.PDeriv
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

-- Lax435692.Dimension
section
namespace Lax435692.Dimension
end Lax435692.Dimension
end

-- Lax435692.Multiplicity
section
namespace Lax435692.Multiplicity
end Lax435692.Multiplicity
end

-- Lax435692.EffectiveDecomposition
section
namespace Lax435692.EffectiveDecomposition

open Dimension Multiplicity

def budget (c n D : ℕ) : ℕ := (D + 2) ^ ((n + 2) ^ (c * (n + 1)))

end Lax435692.EffectiveDecomposition
end

-- Lax435692.Iteration
section
namespace Lax435692.Iteration

open EffectiveDecomposition

def step (c n d u : ℕ) := u + budget c n (d * u)

def majorant (c n d : ℕ) := (d+2) ^ ((4 * (n+2) ^ (c * (n+1))) ^ n)

axiom estimate (c n d : ℕ) : (step c n d)^[n] 1 ≤ majorant c n d

end Lax435692.Iteration
end
