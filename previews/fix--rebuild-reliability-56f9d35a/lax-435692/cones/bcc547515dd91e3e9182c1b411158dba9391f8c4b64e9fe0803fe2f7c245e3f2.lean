-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Ring.Finset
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

-- Lax435692.RationalSystem
section
namespace Lax435692.RationalSystem

open MvPolynomial

abbrev Param (n d m : ℕ) := (Fin (d+1) × Fin n × Fin n) ⊕ Fin m

abbrev Coeff (n d m : ℕ) := MvPolynomial (Option (Param n d m)) ℂ

abbrev Rows (n d m : ℕ) := Fin n → Fin n → Coeff n d m

variable {n d m : ℕ}

noncomputable def den (n d m : ℕ) : Coeff n d m :=
  ∏ j : Fin m, (X none - X (some (.inr j)))

noncomputable def numerator (n d m : ℕ) : Rows n d m :=
  fun i j => ∑ k : Fin (d+1), X (some (.inl (k,i,j))) * X none ^ k.val

noncomputable def valAt (a : Param n d m → ℂ) (z : ℂ) :=
  eval (fun u : Option (Param n d m) => u.elim z a)

def Solution (a : Param n d m → ℂ) (x : Fin n → ℂ → ℂ) (U : Set ℂ) : Prop :=
  (∀ i, AnalyticOnNhd ℂ (x i) U) ∧
  ∀ z ∈ U, ∀ i, valAt a z (den n d m) * deriv (x i) z =
    ∑ j, valAt a z (numerator n d m i j) * x j z

noncomputable def observable (ξ : Fin n → ℂ) (x : Fin n → ℂ → ℂ) (z : ℂ) :=
  ∑ i, ξ i * x i z

end Lax435692.RationalSystem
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

-- Lax435692.ConvexDomains
section
namespace Lax435692.ConvexDomains

open Growth RationalSystem ScalarEquation

def Admissible {n d m : ℕ} (a : Param n d m → ℂ) (R : ℝ) (U : Set ℂ) : Prop :=
  IsOpen U ∧ Convex ℝ U ∧ ∀ z ∈ U, ‖z‖ < R ∧ ∀ j, 1/R < ‖z-a (.inr j)‖

/-- Appendix B, Corollary 1 (§B.2). Zero bound on a convex domain. -/
axiom appendix_b_corollary_1_convex : ∃ B : ℕ → ℕ → ℕ, Primrec₂ B ∧ FourExp B ∧
    ∀ {n d m : ℕ} {R : ℝ}, 1 ≤ d → m ≤ d → 1 ≤ R →
    ∀ a : Param n d m → ℂ, (∀ i, ‖a i‖ ≤ R) → Function.Injective (fun j => a (.inr j)) →
    ∀ (x : Fin n → ℂ → ℂ) (ξ : Fin n → ℂ) (U : Set ℂ), Admissible a R U →
      Solution a x U → ZerosLE (observable ξ x) U ((2+R)^B n d)

end Lax435692.ConvexDomains
end
