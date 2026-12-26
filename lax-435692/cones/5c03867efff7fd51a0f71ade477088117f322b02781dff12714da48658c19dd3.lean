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

noncomputable def chain (p : ℕ → R) (k : ℕ) : Ideal R :=
  Ideal.span (Set.range fun i : Fin (k + 1) => p i)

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

def jets (D : Derivation K R R) (p : R) (k : ℕ) : R := D^[k] p

/-- Lemma 7 (§4.3). Convexity of chains of consecutive derivatives. -/
axiom lemma_7_convex (D : Derivation K R R) (p : R) : IsConvex (chain (jets D p))

end Lax435692.Derivatives
end
