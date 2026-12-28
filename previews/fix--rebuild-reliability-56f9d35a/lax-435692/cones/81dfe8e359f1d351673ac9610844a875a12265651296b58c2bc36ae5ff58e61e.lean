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
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Finsupp.Weight
import Mathlib.Data.List.Sort
import Mathlib.RingTheory.Ideal.Colon
import Mathlib.RingTheory.Ideal.Operations
import Mathlib.RingTheory.Noetherian.Defs
import Mathlib.RingTheory.Polynomial.Basic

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

def Identity (v : FieldData K n) (p : Test K n) (m : ℕ) (a : ℕ → Test K n) : Prop :=
  let q := jets (lie (extended v)) p
  q m = ∑ i ∈ Finset.range m, a (i+1) * q (m-(i+1))

end Lax435692.Trajectory
end

-- Lax435692.Universal
section
namespace Lax435692.Universal

open LieDerivative Derivatives Trajectory MvPolynomial

variable {K : Type*} [NontriviallyNormedField K] {n d : ℕ}

noncomputable def fieldAt (r : K) (v : FieldData K n) : Fin (n+1) → Test K n :=
  Fin.cons (C r) v

def ScaledIdentity (r : K) (v : FieldData K n) (p : Test K n) (m : ℕ)
    (a : ℕ → Test K n) : Prop :=
  let q := jets (lie (fieldAt r v)) p
  q m = ∑ i ∈ Finset.range m, a (i+1) * q (m-(i+1))

universe u

end Lax435692.Universal
end

-- Lax435692.Dilation
section
namespace Lax435692.Dilation

open Trajectory Universal MvPolynomial

variable {n d m : ℕ}

noncomputable def dilate (t : ℂ) : Test ℂ n →ₐ[ℂ] Test ℂ n :=
  bind₁ fun i => C t * X i

noncomputable def scaled (d : ℕ) (W : ℝ) (v : FieldData ℂ n) : FieldData ℂ n :=
  fun i => C ((W:ℂ)^(d+1))⁻¹ * dilate W (v i)

axiom transport {W : ℝ} (hw : 1 ≤ W) {v : FieldData ℂ n} {p : Test ℂ n}
    {a : ℕ → Test ℂ n}
    (h : ScaledIdentity ((W:ℂ)^(d+1))⁻¹ (scaled d W v) (dilate W p) m a) :
    Identity v p m (fun j => C (((W:ℂ)^d)^j) * dilate (W:ℂ)⁻¹ (a j))

end Lax435692.Dilation
end
