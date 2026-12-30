-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.FieldTheory.RatFunc.AsPolynomial
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.RingTheory.IntegralClosure.IntegrallyClosed
import Mathlib.RingTheory.LaurentSeries
import Mathlib.RingTheory.Polynomial.DegreeLT
import Mathlib.RingTheory.PowerSeries.Inverse
import Mathlib.RingTheory.PowerSeries.Substitution

-- Lax641446.TowerIntegral
section
namespace Lax641446.TowerIntegral
end Lax641446.TowerIntegral
end

-- Lax641446.TowerAmbient
section
namespace Lax641446.TowerAmbient

open Polynomial Lax641446.TowerIntegral

open scoped BigOperators Classical

noncomputable section

variable {K : Type} [Field K]

abbrev Num (A : Finset K) (H : ℕ) := degreeLT K ((A.card+1)*H+1)

end

end Lax641446.TowerAmbient
end
