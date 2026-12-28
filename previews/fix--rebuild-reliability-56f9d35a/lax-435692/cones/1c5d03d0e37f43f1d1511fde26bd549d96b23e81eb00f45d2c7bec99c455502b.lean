-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.MvPolynomial.Degrees
import Mathlib.Algebra.MvPolynomial.Monad
import Mathlib.Algebra.MvPolynomial.PDeriv
import Mathlib.Data.Complex.Basic
import Mathlib.Data.Set.Lattice
import Mathlib.Logic.Function.Iterate
import Mathlib.RingTheory.Ideal.Colon
import Mathlib.RingTheory.Ideal.IsPrimary
import Mathlib.RingTheory.Ideal.Operations
import Mathlib.RingTheory.KrullDimension.Field
import Mathlib.RingTheory.KrullDimension.Polynomial
import Mathlib.RingTheory.Length
import Mathlib.RingTheory.Localization.AtPrime.Basic
import Mathlib.RingTheory.Noetherian.Defs
import Mathlib.RingTheory.Nullstellensatz
import Mathlib.RingTheory.Polynomial.Basic

-- Lax435692.IdealChain
section
namespace Lax435692.IdealChain

variable {R : Type*} [CommRing R]

noncomputable def chain (p : ℕ → R) (k : ℕ) : Ideal R :=
  Ideal.span (Set.range fun i : Fin (k + 1) => p i)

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

open MvPolynomial Derivatives

abbrev Poly (K : Type*) [CommRing K] (n : ℕ) := MvPolynomial (Fin n) K

variable {K : Type*} [CommRing K] {n : ℕ}

end Lax435692.LieDerivative
end

-- Lax435692.Dimension
section
namespace Lax435692.Dimension
end Lax435692.Dimension
end

-- Lax435692.Escape
section
namespace Lax435692.Escape

variable {α : Type*} (P : α → α) (H : Set α)

def locus (k : ℕ) : Set α := {x | ∀ i ≤ k, P^[i] x ∈ H}

end Lax435692.Escape
end

-- Lax435692.PolynomialMap
section
namespace Lax435692.PolynomialMap

open Dimension LieDerivative MvPolynomial

variable {K : Type*} [CommRing K] {n : ℕ}

noncomputable def act (v : Fin n → Poly K n) (x : Fin n → K) : Fin n → K :=
  fun i => eval x (v i)

def surface (p : Poly K n) := {x : Fin n → K | eval x p = 0}

noncomputable def pull (v : Fin n → Poly K n) (p : Poly K n) (j : ℕ) :=
  (bind₁ v)^[j] p

axiom locus_eq {F : Type*} [Field F] (v : Fin n → Poly F n) (p : Poly F n) (k : ℕ) :
    Escape.locus (act v) (surface p) k =
      zeroLocus F (IdealChain.chain (pull v p) k)

end Lax435692.PolynomialMap
end
