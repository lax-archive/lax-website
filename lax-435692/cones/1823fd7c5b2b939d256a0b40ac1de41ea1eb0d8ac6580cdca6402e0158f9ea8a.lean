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
import Mathlib.Data.List.Sort
import Mathlib.RingTheory.Ideal.Colon
import Mathlib.RingTheory.Ideal.Operations
import Mathlib.RingTheory.Noetherian.Defs
import Mathlib.RingTheory.Polynomial.Basic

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

def Scalar (k : ℕ) (c : Fin (k+1) → Coeff n d m) : Prop :=
  ∀ (a : Param n d m → ℂ) (x : Fin n → ℂ → ℂ) (U : Set ℂ), IsOpen U →
    Solution a x U → ∀ (ξ : Fin n → ℂ) (z : ℂ), z ∈ U →
    let y := observable ξ x
    let Δ := valAt a z (den n d m)
    Δ^(k+1) * iteratedDeriv (k+1) y z =
      ∑ j : Fin (k+1), valAt a z (c j) * (Δ^j.val * iteratedDeriv j.val y z)

end Lax435692.RationalSystem
end

-- Lax435692.Elimination
section
namespace Lax435692.Elimination

open RationalSystem

variable {n d m : ℕ}

axiom universal (n d m : ℕ) : ∃ k, ∃ c : Fin (k+1) → Coeff n d m, Scalar k c

end Lax435692.Elimination
end
