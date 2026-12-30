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

-- Lax641446.TowerPlaces
section
namespace Lax641446.TowerPlaces

open Lax641446.TowerIntegral Lax641446.TowerInfinity

noncomputable section

variable {K : Type} [Field K]

def constant (a : K) : LaurentSeries K := incl K (PowerSeries.C a)

def samePart (v w : LaurentSeries K) : Prop := ∃ h : PowerSeries K, v=w+incl K h

axiom descend_run [CharP K 2] (s : ℕ) (positive : 0<s) (c : K) (nonzero : c≠0) (fixed : c^(2^s)=c)
    (n : ℕ) (x : ℕ → PowerSeries K) (y : ℕ → LaurentSeries K) (initial : samePart (y 0) (constant c/incl K (x 0)))
    (zero : ∀ j, j<n → (x j).constantCoeff=0) (nz : ∀ j, j<n → x j≠0)
    (back : ∀ j, j<n → (incl K (x j))^(2^s)+incl K (x j)=rhs (2^s) (incl K (x (j+1))))
    (step : ∀ j, j<n → (y (j+1))^(2^s)+y (j+1)=rhs (2^s) (y j)) :
    ∀ j, j≤n → samePart (y j) (constant c/incl K (x j))

end

end Lax641446.TowerPlaces
end
