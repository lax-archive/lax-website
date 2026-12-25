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

-- Lax435692.IdealChain
section
namespace Lax435692.IdealChain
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

open Set Filter LieDerivative MvPolynomial Derivatives

open scoped Topology

variable {K : Type*} [NontriviallyNormedField K] {n : ℕ}

abbrev Test (K : Type*) [NontriviallyNormedField K] (n : ℕ) := Poly K (n+1)

abbrev FieldData (K : Type*) [NontriviallyNormedField K] (n : ℕ) :=
  Fin n → Test K n

noncomputable def extended (v : FieldData K n) : Fin (n+1) → Test K n :=
  Fin.cons 1 v

def DataBound (v : FieldData K n) (d : ℕ) (R : ℝ) : Prop :=
  ∀ i, (v i).totalDegree ≤ d ∧ ∀ α, ‖(v i).coeff α‖ ≤ R

def Identity (v : FieldData K n) (p : Test K n) (m : ℕ) (a : ℕ → Test K n) : Prop :=
  let q := jets (lie (extended v)) p
  q m = ∑ i ∈ Finset.range m, a (i+1) * q (m-(i+1))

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

end Lax435692.CoefficientBounds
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

axiom coefficients {n d H m : ℕ} (hH : 0 < H)
    {a : ℕ → Family ℂ n d} (h : Relation m a)
    (hs : ∀ i < m, CoefficientBounds.size (a (i+1)) ≤ H)
    {R : ℝ} {v : FieldData ℂ n} (hv : DataBound v d R)
    {p : Test ℂ n} (hp : p.totalDegree ≤ d) :
    ∃ b : ℕ → Test ℂ n, Identity v p m b ∧ ∀ i < m,
      ∀ z : Fin (n+1) → ℂ, (∀ j, ‖z j‖ ≤ width R) →
        ‖MvPolynomial.eval z (b (i+1))‖ ≤ (scale H d R)^(i+1)

end Lax435692.ComplexReduction
end
