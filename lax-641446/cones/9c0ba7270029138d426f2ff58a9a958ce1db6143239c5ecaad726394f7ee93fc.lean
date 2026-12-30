-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.CharP.Two
import Mathlib.RingTheory.AdjoinRoot
import Mathlib.RingTheory.Discriminant
import Mathlib.RingTheory.LaurentSeries
import Mathlib.RingTheory.Polynomial.Eisenstein.Basic
import Mathlib.RingTheory.PowerSeries.Substitution

-- Lax641446.TowerPole
section
namespace Lax641446.TowerPole

open Polynomial

noncomputable section

variable {K : Type} [Field K]

def reciprocal (a : PowerSeries K) (r : ℕ) : Polynomial (PowerSeries K) :=
  X^r - (C a * X^(r-1) + C a)

def localPolynomial (a : PowerSeries K) (r : ℕ) : Polynomial (LaurentSeries K) :=
  (reciprocal a r).map (algebraMap (PowerSeries K) (LaurentSeries K))

end

end Lax641446.TowerPole
end

-- Lax641446.TowerDiscriminant
section
namespace Lax641446.TowerDiscriminant

open Polynomial Lax641446.TowerPole

noncomputable section

variable {K : Type} [Field K]

axiom trace [CharP K 2] (a : PowerSeries K) (order : a.order=1) (s : ℕ) (positive : 0<s) :
    let r := 2^s
    ∃ δ : PowerSeries K, δ.order=2*(r-1 : ℕ) ∧
      Algebra.discr (LaurentSeries K) (fun i : Fin r => (AdjoinRoot.root (localPolynomial a r))^(i:ℕ)) =
        algebraMap (PowerSeries K) (LaurentSeries K) δ

end

end Lax641446.TowerDiscriminant
end
