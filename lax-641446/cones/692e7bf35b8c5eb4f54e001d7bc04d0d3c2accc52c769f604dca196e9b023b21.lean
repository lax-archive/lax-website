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

axiom irreducible (a : PowerSeries K) (order : a.order=1) (r : ℕ) (large : 1<r) :
    Irreducible (X^r + X - C ((algebraMap (PowerSeries K) (LaurentSeries K) a)⁻¹))

end

end Lax641446.TowerPole
end
