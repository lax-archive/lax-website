-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.CharP.Two
import Mathlib.FieldTheory.IsAlgClosed.Basic
import Mathlib.FieldTheory.Separable
import Mathlib.RingTheory.AdjoinRoot
import Mathlib.RingTheory.Discriminant
import Mathlib.RingTheory.IntegralClosure.IntegrallyClosed
import Mathlib.RingTheory.LaurentSeries
import Mathlib.RingTheory.Norm.Transitivity
import Mathlib.RingTheory.Polynomial.Eisenstein.Basic
import Mathlib.RingTheory.PowerSeries.Expand
import Mathlib.RingTheory.PowerSeries.Inverse
import Mathlib.RingTheory.PowerSeries.Substitution

-- Lax641446.TowerIntegral
section
namespace Lax641446.TowerIntegral

noncomputable section

variable {K : Type} [Field K]

abbrev incl (K : Type) [Field K] := algebraMap (PowerSeries K) (LaurentSeries K)

end

end Lax641446.TowerIntegral
end

-- Lax641446.TowerInfinity
section
namespace Lax641446.TowerInfinity

open Polynomial Lax641446.TowerIntegral

noncomputable section

variable {K F : Type} [Field K] [Field F]

def rhs (r : ℕ) (x : F) := ((x⁻¹)^r + x⁻¹)⁻¹

end

end Lax641446.TowerInfinity
end

-- Lax641446.TowerZeroBranches
section
namespace Lax641446.TowerZeroBranches

open Lax641446.TowerIntegral Lax641446.TowerInfinity

noncomputable section

inductive Branches (K : Type) [Field K] (r : ℕ) : ℕ → LaurentSeries K → Type where
  | stop (x : LaurentSeries K) : Branches K r 0 x
  | ramify (n : ℕ) (x : LaurentSeries K) (pole : (rhs r x).order= -1) : Branches K r n x
  | split {n : ℕ} {x : LaurentSeries K} (roots : Fin r ↪ LaurentSeries K)
      (equations : ∀ i, (roots i)^r+roots i=rhs r x)
      (above : ∀ i, Branches K r n (roots i)) : Branches K r (n+1) x

axiom at_zero {K : Type} [Field K] [CharP K 2] [IsAlgClosed K] (s : ℕ) (positive : 0<s) (n : ℕ) :
    Nonempty (Branches K (2^s) n (incl K PowerSeries.X))

end

end Lax641446.TowerZeroBranches
end
