-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.CharP.Two
import Mathlib.LinearAlgebra.Dimension.Constructions
import Mathlib.RingTheory.AdjoinRoot
import Mathlib.RingTheory.AlgebraTower
import Mathlib.RingTheory.Discriminant
import Mathlib.RingTheory.IntegralClosure.IntegrallyClosed
import Mathlib.RingTheory.LaurentSeries
import Mathlib.RingTheory.Norm.Transitivity
import Mathlib.RingTheory.Polynomial.Eisenstein.Basic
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

-- Lax641446.TowerField
section
namespace Lax641446.TowerField

open Lax641446.TowerInfinity Lax641446.TowerIntegral

open scoped BigOperators Classical

noncomputable section

structure Level (K : Type) [Field K] (r n : ℕ) where
  F : Type
  [field : Field F]
  [base : Algebra (RatFunc K) F]
  x : Fin (n+1) → F
  initial : x (Fin.last n) = algebraMap (RatFunc K) F RatFunc.X⁻¹
  equations : ∀ i : Fin n, (x i.castSucc)^r + x i.castSucc = rhs r (x i.succ)
  basis : Module.Basis (Fin n → Fin r) (RatFunc K) F
  monomials : ∀ u, basis u = ∏ i : Fin n, (x i.castSucc)^(u i:ℕ)
  trace_one : ∀ [CharP K 2] (s : ℕ), 0<s → r=2^s → Algebra.discr (RatFunc K) basis=1
  embed : F →+* LaurentSeries K
  pole : embed (x 0) = (incl K PowerSeries.X)⁻¹

attribute [instance] Level.field Level.base

end

end Lax641446.TowerField
end

-- Lax641446.TowerCompanion
section
namespace Lax641446.TowerCompanion

open Lax641446.TowerField Lax641446.TowerInfinity

inductive Term where
  | zero | one | first | reciprocal
  | add (a b : Term) | neg (a : Term) | mul (a b : Term)
  deriving Repr

namespace Term

end Term

abbrev Index (r n : ℕ) := Fin n → Fin r

abbrev Entries (r n : ℕ) := Index r n → Index r n → Term

def same {r n : ℕ} (i j : Index r n) : Bool := finFunctionFinEquiv i == finFunctionFinEquiv j

def lift {r n : ℕ} (A : Entries r n) : Entries r (n+1) := fun i j =>
  if i 0=j 0 then A (Fin.tail i) (Fin.tail j) else .zero

def companion {r n : ℕ} (B : Entries r n) : Entries r (n+1) := fun i j =>
  if (j 0).val+1<r then
    if (i 0).val=(j 0).val+1 ∧ same (Fin.tail i) (Fin.tail j) then .one else .zero
  else
    .add (if (i 0).val=0 then B (Fin.tail i) (Fin.tail j) else .zero)
      (.neg (if (i 0).val=1 ∧ same (Fin.tail i) (Fin.tail j) then .one else .zero))

end Lax641446.TowerCompanion
end
