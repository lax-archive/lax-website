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
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Finsupp.Weight
import Mathlib.Data.List.Sort
import Mathlib.RingTheory.Ideal.Colon
import Mathlib.RingTheory.Ideal.Operations
import Mathlib.RingTheory.Noetherian.Defs
import Mathlib.RingTheory.Polynomial.Basic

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

-- Lax435692.Trajectory
section
namespace Lax435692.Trajectory

open Set Filter LieDerivative MvPolynomial Derivatives

open scoped Topology

variable {K : Type*} [NontriviallyNormedField K] {n : ℕ}

abbrev Test (K : Type*) [NontriviallyNormedField K] (n : ℕ) := Poly K (n+1)

end Lax435692.Trajectory
end

-- Lax435692.Universal
section
namespace Lax435692.Universal

open LieDerivative Derivatives Trajectory MvPolynomial

abbrev Exponents (n d : ℕ) := {e : Fin (n+1) →₀ ℕ // e.degree ≤ d}

noncomputable instance (n d : ℕ) : Fintype (Exponents n d) :=
  (Finsupp.finite_of_degree_le (σ := Fin (n+1)) d).fintype

variable {K : Type*} [NontriviallyNormedField K] {n d : ℕ}

universe u

end Lax435692.Universal
end

-- Lax435692.PolynomialBox
section
namespace Lax435692.PolynomialBox

open Trajectory Universal MvPolynomial

variable {n d H : ℕ}

def Large (n d H : ℕ) : Prop :=
  0 < H ∧ (d+1) * Fintype.card (Exponents n d) ≤ H

axiom bounds (hH : Large n d H) {W : ℝ} (hw : 1 ≤ W)
    (p : Test ℂ n) (hp : p.totalDegree ≤ d) (hc : ∀ e, ‖coeff e p‖ ≤ W)
    {z y : Fin (n+1) → ℂ} (hz : ∀ j, ‖z j‖ ≤ W) (hy : ∀ j, ‖y j‖ ≤ W)
    {δ : ℝ} (hδ : 0 ≤ δ) (hd : ∀ j, ‖z j - y j‖ ≤ δ) :
    ‖eval z p‖ ≤ (H*W^d) * W ∧ ‖eval z p - eval y p‖ ≤ (H*W^d) * δ

end Lax435692.PolynomialBox
end
