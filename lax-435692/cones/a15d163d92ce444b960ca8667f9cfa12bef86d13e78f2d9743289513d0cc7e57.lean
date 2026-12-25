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

abbrev FieldData (K : Type*) [NontriviallyNormedField K] (n : ℕ) :=
  Fin n → Test K n

def DataBound (v : FieldData K n) (d : ℕ) (R : ℝ) : Prop :=
  ∀ i, (v i).totalDegree ≤ d ∧ ∀ α, ‖(v i).coeff α‖ ≤ R

end Lax435692.Trajectory
end

-- Lax435692.Universal
section
namespace Lax435692.Universal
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

axiom unit {W : ℝ} (hw : 1 ≤ W) {v : FieldData ℂ n} (hv : DataBound v d W) :
    DataBound (scaled d W v) d 1

end Lax435692.Dilation
end
