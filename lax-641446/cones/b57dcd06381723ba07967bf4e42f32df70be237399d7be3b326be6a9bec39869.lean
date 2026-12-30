-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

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

axiom reciprocal_data (a : PowerSeries K) (order : a.order=1) (r : ℕ) (large : 1<r) :
    (reciprocal a r).Monic ∧ (reciprocal a r).natDegree=r ∧ Irreducible (localPolynomial a r)

end

end Lax641446.TowerPole
end
