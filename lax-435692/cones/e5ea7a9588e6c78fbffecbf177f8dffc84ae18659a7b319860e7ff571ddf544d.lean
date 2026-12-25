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

def graph (x : K → Fin n → K) (t : K) : Fin (n+1) → K := Fin.cons t (x t)

noncomputable def observe (x : K → Fin n → K) (p : Test K n) (t : K) : K :=
  eval (graph x t) p

noncomputable def extended (v : FieldData K n) : Fin (n+1) → Test K n :=
  Fin.cons 1 v

def Solves (v : FieldData K n) (x : K → Fin n → K) (U : Set K) : Prop :=
  (∀ i, AnalyticOnNhd K (fun t => x t i) U) ∧
  ∀ t ∈ U, ∀ᶠ u in 𝓝 t, ∀ i, HasDerivAt (fun s => x s i) (observe x (v i) u) u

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
end Lax435692.Universal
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

noncomputable def radius (H d : ℕ) (R : ℝ) := 1 / (8 * scale H d R)

def ScalarData (n d H Z : ℕ) : Prop :=
  ∀ {R : ℝ}, 0 ≤ R → ∀ (v : FieldData ℂ n) (t : ℂ) (y : Fin n → ℂ),
    DataBound v d R → ‖t‖ ≤ R → (∀ i, ‖y i‖ ≤ R) →
    let U := ball t (radius H d R)
    ∃ x, x t = y ∧ Solves v x U ∧
      ∀ p : Test ℂ n, p.totalDegree ≤ d →
      ∃ (m : ℕ) (a : ℕ → Test ℂ n), 0 < m ∧ m ≤ Z + 1 ∧
        Identity v p m a ∧ ∀ i < m, ∀ z ∈ U,
          ‖observe x (a (i+1)) z‖ ≤ (scale H d R)^(i+1)

axiom uniform {n d : ℕ} (hn : 1 ≤ n) (hd : 1 ≤ d) :
    ∃ H Z : ℕ, 0 < H ∧ ScalarData n d H Z

end Lax435692.ComplexReduction
end
