-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.MvPolynomial.PDeriv
import Mathlib.RingTheory.Ideal.Colon
import Mathlib.RingTheory.Ideal.Operations
import Mathlib.RingTheory.Noetherian.Defs

-- Lax435692.IdealChain
section
namespace Lax435692.IdealChain

variable {R : Type*} [CommRing R]

def StableFrom (I : ℕ → Ideal R) (k : ℕ) : Prop :=
  ∀ j, k ≤ j → I j = I k

abbrev ratio (I : ℕ → Ideal R) (k : ℕ) : Ideal R :=
  (I k).colon (I (k + 1) : Set R)

def IsConvex (I : ℕ → Ideal R) : Prop :=
  Monotone I ∧ Monotone (ratio I)

end Lax435692.IdealChain
end

-- Lax435692.Derivatives
section
namespace Lax435692.Derivatives

open IdealChain

variable {K R : Type*} [CommRing K] [CommRing R] [Algebra K R]

/-- Corollary 3 (§4.3). Equality persists in a convex chain. -/
axiom corollary_3_stable {I : ℕ → Ideal R} (h : IsConvex I) {k : ℕ}
    (he : I k = I (k + 1)) : StableFrom I k

end Lax435692.Derivatives
end
