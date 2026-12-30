-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.RingTheory.IntegralClosure.IntegrallyClosed
import Mathlib.RingTheory.LaurentSeries
import Mathlib.RingTheory.PowerSeries.Inverse
import Mathlib.RingTheory.PowerSeries.Substitution

-- Lax641446.TowerIntegral
section
namespace Lax641446.TowerIntegral

noncomputable section

variable {K : Type} [Field K]

abbrev incl (K : Type) [Field K] := algebraMap (PowerSeries K) (LaurentSeries K)

def parameterMap (z : PowerSeries K) (hz : z.constantCoeff=0) : PowerSeries K →+* PowerSeries K :=
  (PowerSeries.substAlgHom (R:=K) (PowerSeries.HasSubst.of_constantCoeff_zero hz)).toRingHom

axiom local_field (r : ℕ) (positive : 0<r) (z : PowerSeries K) (order : z.order=r) (hz : z.constantCoeff=0) :
    ∃ ι : LaurentSeries K →+* LaurentSeries K, Function.Injective ι ∧
      (∀ a : PowerSeries K, ι (incl K a)=incl K (parameterMap z hz a)) ∧
      ∀ y : LaurentSeries K, ((incl K).comp (parameterMap z hz)).IsIntegralElem y ↔ y∈Set.range (incl K)

end

end Lax641446.TowerIntegral
end
