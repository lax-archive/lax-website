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
end Lax435692.Universal
end

-- Lax435692.CoefficientBounds
section
namespace Lax435692.CoefficientBounds

open Trajectory Universal MvPolynomial

variable {n d : ℕ}

noncomputable def mass {K σ : Type*} [NontriviallyNormedField K] (q : MvPolynomial σ K) : ℝ :=
  ∑ e ∈ q.support, ‖coeff e q‖

end Lax435692.CoefficientBounds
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

noncomputable def rows (n d m : ℕ) : ℕ → Rows n d m
  | 0 => fun i j => if i = j then 1 else 0
  | k+1 => fun i j =>
    den n d m * pderiv none (rows n d m k i j) +
    (∑ l, rows n d m k i l * numerator n d m l j) -
    k * pderiv none (den n d m) * rows n d m k i j

def Relation (k : ℕ) (c : Fin (k+1) → Coeff n d m) : Prop :=
  rows n d m (k+1) = ∑ j, c j • rows n d m j

end Lax435692.RationalSystem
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

def FourExp (B : ℕ → ℕ → ℕ) : Prop :=
  ∃ (C : ℝ) (N : ℕ), ∀ n d : ℕ, N ≤ n → N ≤ d →
    (B n d : ℝ) ≤ Real.exp (Real.exp (Real.exp (Real.exp (4*n*Real.log d + C))))

def ChainEstimate (L : ℕ → ℕ → ℕ) : Prop :=
  Primrec₂ L ∧ (∃ C : ℕ, ∀ n d, 2 ≤ n → 2 ≤ d → L n d ≤ d ^ (n ^ (C*n^2))) ∧
  ∀ {n d : ℕ} (v : Fin n → RingN n) (p : RingN n),
    (∀ i, (v i).totalDegree ≤ d+1) → p.totalDegree ≤ d →
      LengthLE (chain (jets (lie v) p)) (L n d)

end Lax435692.Growth
end

-- Lax435692.LinearSystems
section
namespace Lax435692.LinearSystems

open Growth RationalSystem

def LogBound {n d m k : ℕ} (u : ℕ) (c : Fin (k+1) → Coeff n d m) : Prop :=
  k+1 ≤ u ∧ m ≤ u ∧ ∀ i, (c i).totalDegree ≤ u ∧ CoefficientBounds.mass (c i) ≤ 2^u

axiom effective (L : ℕ → ℕ → ℕ) (hL : ChainEstimate L) :
    ∃ B : ℕ → ℕ → ℕ, Primrec₂ B ∧ FourExp B ∧ ∀ n d m : ℕ, 1 ≤ d → m ≤ d →
      ∃ (k u : ℕ) (c : Fin (k+1) → Coeff n d m),
        7*u+10 ≤ B n d ∧ LogBound u c ∧ Relation k c

end Lax435692.LinearSystems
end
