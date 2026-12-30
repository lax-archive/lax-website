-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.RingTheory.PowerSeries.Inverse
import Mathlib.RingTheory.PowerSeries.Substitution

-- Lax641446.TowerLattice
section
namespace Lax641446.TowerLattice

open scoped BigOperators

noncomputable section

variable {K : Type} [Field K]

def assemble {r : ℕ} (z : PowerSeries K) (u : Fin r → PowerSeries K) : PowerSeries K :=
  ∑ i : Fin r, PowerSeries.X^(i:ℕ) * (u i).subst z

axiom basis (r : ℕ) (positive : 0<r) (z : PowerSeries K) (order : z.order=r) :
    Function.Bijective (assemble (r:=r) z)

end

end Lax641446.TowerLattice
end
