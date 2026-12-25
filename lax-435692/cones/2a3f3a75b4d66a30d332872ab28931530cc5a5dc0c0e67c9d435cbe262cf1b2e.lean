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

variable {R : Type*} [CommRing R]

noncomputable def chain (p : ℕ → R) (k : ℕ) : Ideal R :=
  Ideal.span (Set.range fun i : Fin (k + 1) => p i)

def StableFrom (I : ℕ → Ideal R) (k : ℕ) : Prop :=
  ∀ j, k ≤ j → I j = I k

def LengthLE (I : ℕ → Ideal R) (b : ℕ) : Prop :=
  ∃ k, k + 1 ≤ b ∧ StableFrom I k

end Lax435692.IdealChain
end

-- Lax435692.Derivatives
section
namespace Lax435692.Derivatives

open IdealChain

variable {K R : Type*} [CommRing K] [CommRing R] [Algebra K R]

def jets (D : Derivation K R R) (p : R) (k : ℕ) : R := D^[k] p

end Lax435692.Derivatives
end

-- Lax435692.LieDerivative
section
namespace Lax435692.LieDerivative

open MvPolynomial Derivatives

abbrev Poly (K : Type*) [CommRing K] (n : ℕ) := MvPolynomial (Fin n) K

variable {K : Type*} [CommRing K] {n : ℕ}

noncomputable def lie (v : Fin n → Poly K n) : Derivation K (Poly K n) (Poly K n) :=
  mkDerivation K v

end Lax435692.LieDerivative
end

-- Lax435692.Trajectory
section
namespace Lax435692.Trajectory
end Lax435692.Trajectory
end

-- Lax435692.Universal
section
namespace Lax435692.Universal

open LieDerivative Derivatives Trajectory MvPolynomial

abbrev Exponents (n d : ℕ) := {e : Fin (n+1) →₀ ℕ // e.degree ≤ d}

noncomputable instance (n d : ℕ) : Fintype (Exponents n d) :=
  (Finsupp.finite_of_degree_le (σ := Fin (n+1)) d).fintype

abbrev Param (n d : ℕ) := Option (Fin (n+1) × Exponents n d)

abbrev Coeffs (K : Type*) [CommRing K] (n d : ℕ) := MvPolynomial (Param n d) K

abbrev Family (K : Type*) [CommRing K] (n d : ℕ) := Poly (Coeffs K n d) (n+1)

variable {K : Type*} [NontriviallyNormedField K] {n d : ℕ}

noncomputable def block (K : Type*) [NontriviallyNormedField K] (n d : ℕ) (b : Fin (n+1)) :
    Family K n d := ∑ e : Exponents n d, monomial e.val (X (some (b,e)))

noncomputable def velocity (K : Type*) [NontriviallyNormedField K] (n d : ℕ) :
    Fin (n+1) → Family K n d := Fin.cons (C (X none)) fun i => block K n d i.succ

def Relation (m : ℕ) (a : ℕ → Family K n d) : Prop :=
  let q := jets (lie (velocity K n d)) (block K n d 0)
  q m = ∑ i ∈ Finset.range m, a (i+1) * q (m-(i+1))

universe u

end Lax435692.Universal
end

-- Lax435692.CoefficientBounds
section
namespace Lax435692.CoefficientBounds

open Trajectory Universal MvPolynomial

variable {n d : ℕ}

noncomputable def mass {K σ : Type*} [NontriviallyNormedField K] (q : MvPolynomial σ K) : ℝ :=
  ∑ e ∈ q.support, ‖coeff e q‖

noncomputable def size {K : Type*} [NontriviallyNormedField K] (q : Family K n d) : ℝ :=
  ∑ e ∈ q.support, mass (coeff e q)

noncomputable def degree {K : Type*} [NontriviallyNormedField K] (q : Family K n d) : ℕ :=
  q.totalDegree + q.support.sup fun e => (coeff e q).totalDegree

end Lax435692.CoefficientBounds
end

-- Lax435692.Dimension
section
namespace Lax435692.Dimension

open LieDerivative

abbrev RingN (n : ℕ) := Poly ℂ n

variable {n : ℕ}

end Lax435692.Dimension
end

-- Lax435692.Growth
section
namespace Lax435692.Growth

open Dimension Derivatives LieDerivative IdealChain

def universalDim (n d : ℕ) := (n+1) * (1 + Nat.choose (n+1+d) d)

def ChainEstimate (L : ℕ → ℕ → ℕ) : Prop :=
  Primrec₂ L ∧ (∃ C : ℕ, ∀ n d, 2 ≤ n → 2 ≤ d → L n d ≤ d ^ (n ^ (C*n^2))) ∧
  ∀ {n d : ℕ} (v : Fin n → RingN n) (p : RingN n),
    (∀ i, (v i).totalDegree ≤ d+1) → p.totalDegree ≤ d →
      LengthLE (chain (jets (lie v) p)) (L n d)

end Lax435692.Growth
end

-- Lax435692.EffectiveUniversal
section
namespace Lax435692.EffectiveUniversal

open Growth CoefficientBounds Universal

def extendedDim (n d : ℕ) := universalDim n d + 2

def order (L : ℕ → ℕ → ℕ) (n d : ℕ) := L (extendedDim n d) (d+1)

def capacity (N d m : ℕ) := (N+d+m+3) ^ (3*(N+1))

def bits (A : ℕ) := A + A^2 + 3*A^3

axiom relation (K : Type) [NontriviallyNormedField K]
    (hK : ∀ z : ℤ, ‖(z : K)‖ = (z.natAbs : ℝ))
    (L : ℕ → ℕ → ℕ) (hL : ChainEstimate L) (n d : ℕ) :
    let A := capacity (extendedDim n d) d (order L n d)
    ∃ (m : ℕ) (a : ℕ → Family K n d), 0 < m ∧ m ≤ order L n d ∧ m ≤ A ∧
      Relation m a ∧ ∀ i < m, degree (a (i+1)) ≤ 2*A ∧ size (a (i+1)) ≤ 2^(bits A)

end Lax435692.EffectiveUniversal
end
