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

-- Lax641446.TowerSplit
section
namespace Lax641446.TowerSplit

open scoped Classical BigOperators

open Polynomial Lax641446.TowerIntegral

noncomputable section

variable {K : Type} [Field K]

def shifted (s : ℕ) (g : LaurentSeries K) (b : PowerSeries K) : Polynomial (LaurentSeries K) :=
  X^(2^s)+X - C (incl K b + g^(2^s)+g)

axiom factor [CharP K 2] [IsAlgClosed K] (s : ℕ) (positive : 0<s) (g : LaurentSeries K) (b : PowerSeries K) :
    ∃ (y : Fin (2^s) ↪ PowerSeries K) (e : AdjoinRoot (shifted s g b) ≃ₐ[LaurentSeries K] (Fin (2^s) → LaurentSeries K)),
      ∀ i, (y i)^(2^s)+y i=b ∧ e (AdjoinRoot.root (shifted s g b)) i=incl K (y i)+g

end

end Lax641446.TowerSplit
end
