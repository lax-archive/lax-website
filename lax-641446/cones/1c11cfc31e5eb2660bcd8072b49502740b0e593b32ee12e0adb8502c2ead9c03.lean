-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.LinearAlgebra.Determinant
import Mathlib.LinearAlgebra.FreeModule.Finite.Quotient
import Mathlib.RingTheory.PowerSeries.Inverse

-- Lax641446.TowerIndex
section
namespace Lax641446.TowerIndex

noncomputable section

variable {K : Type} [Field K]

axiom index (n : ℕ) (f : Module.End (PowerSeries K) (Fin n → PowerSeries K)) (inj : Function.Injective f) :
    Module.finrank K ((Fin n → PowerSeries K) ⧸ LinearMap.range f) = f.det.order.toNat

end

end Lax641446.TowerIndex
end
