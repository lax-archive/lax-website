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

-- Lax435692.Hermite
section
namespace Lax435692.Hermite
end Lax435692.Hermite
end

-- Lax435692.ScalarEquation
section
namespace Lax435692.ScalarEquation

open Set Hermite

variable {K : Type*} [NontriviallyNormedField K]

def ZerosLE (f : K → K) (U : Set K) (B : ℝ) : Prop :=
  ∀ s : Finset K, (s : Set K) ⊆ U →
    ((∑ z ∈ s, (analyticOrderAt f z).toNat : ℕ) : ℝ) ≤ B

end Lax435692.ScalarEquation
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

def Solves (v : FieldData K n) (x : K → Fin n → K) (U : Set K) : Prop :=
  (∀ i, AnalyticOnNhd K (fun t => x t i) U) ∧
  ∀ t ∈ U, ∀ᶠ u in 𝓝 t, ∀ i, HasDerivAt (fun s => x s i) (observe x (v i) u) u

def DataBound (v : FieldData K n) (d : ℕ) (R : ℝ) : Prop :=
  ∀ i, (v i).totalDegree ≤ d ∧ ∀ α, ‖(v i).coeff α‖ ≤ R

end Lax435692.Trajectory
end

-- Lax435692.Dimension
section
namespace Lax435692.Dimension
end Lax435692.Dimension
end

-- Lax435692.Growth
section
namespace Lax435692.Growth

open Dimension Derivatives LieDerivative IdealChain

def FourExp (B : ℕ → ℕ → ℕ) : Prop :=
  ∃ (C : ℝ) (N : ℕ), ∀ n d : ℕ, N ≤ n → N ≤ d →
    (B n d : ℝ) ≤ Real.exp (Real.exp (Real.exp (Real.exp (4*n*Real.log d + C))))

end Lax435692.Growth
end

-- Lax435692.RealIntersections
section
namespace Lax435692.RealIntersections

open Growth Trajectory ScalarEquation Set

def Count (n d B : ℕ) : Prop :=
  ∀ {R : ℝ} {U : Set ℝ}, 0 < R → OrdConnected U →
    ∀ (v : FieldData ℝ n) (p : Test ℝ n) (x : ℝ → Fin n → ℝ),
      DataBound v d R → p.totalDegree ≤ d → Solves v x U →
      (∀ t ∈ U, |t| ≤ R ∧ ∀ i, |x t i| ≤ R) →
        ZerosLE (observe x p) U ((2+R)^B)

/-- Theorem 1 (§1.1). Isolated real intersections with multiplicity. -/
axiom theorem_1_bound : ∃ B : ℕ → ℕ → ℕ, Primrec₂ B ∧ FourExp B ∧
    ∀ n d, Count n d (B n d)

end Lax435692.RealIntersections
end
