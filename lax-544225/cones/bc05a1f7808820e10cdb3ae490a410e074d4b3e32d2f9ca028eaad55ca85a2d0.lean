-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.NNReal.Basic
import Mathlib.Data.NNReal.Defs
import Mathlib.Data.Set.Card
import Mathlib.Order.Defs.PartialOrder
import Mathlib.Order.Interval.Set.Basic

-- Lax544225.SemimetricSpace
section
universe u

namespace Lax544225.SemimetricSpace

open scoped NNReal

/-- Strictly positive real numbers, used for robustness radii. -/
scoped notation "ℝ>0" => {r : ℝ≥0 // 0 < r}

/-- A nonnegative real-valued distance on a carrier. -/
abbrev Distance (S : Type u) := S → S → ℝ≥0

/-- The defining properties of a semimetric space, including a nonempty carrier. -/
def IsSemimetricSpace {S : Type u} (d : Distance S) : Prop :=
  Nonempty S ∧ (∀ x y, d x y = 0 ↔ x = y) ∧ (∀ x y, d x y = d y x)

end Lax544225.SemimetricSpace
end

-- Lax544225.OrderedSemimetric
section
universe u

namespace Lax544225.OrderedSemimetric

open SemimetricSpace

/-- The semimetric, partial-order, and ordered-chain distance laws. -/
def IsOrderedSemimetricSpace {S : Type u} (d : Distance S) (le : S → S → Prop) : Prop :=
  IsSemimetricSpace d ∧ IsPartialOrder S le ∧
    (∀ a b c, le a b → le b c → d a b + d b c ≤ d a c)

end Lax544225.OrderedSemimetric
end

-- Lax544225.PrecisionGaps
section
universe u

namespace Lax544225.PrecisionGaps

open scoped NNReal

open SemimetricSpace OrderedSemimetric

/-- The number of consecutive steps between the endpoints of a closed interval. -/
noncomputable def steps {S : Type u} [Finite S] [PartialOrder S]
    [Std.Total (α := S) (· ≤ ·)] (x y : S) : ℕ :=
  (Set.Icc x y).ncard - 1

/-- The largest average distance per ordered step. -/
noncomputable def deltaUpper {S : Type u} [Finite S] [PartialOrder S]
    [Std.Total (α := S) (· ≤ ·)] [Nontrivial S] (d : Distance S)
    (_hd : IsOrderedSemimetricSpace d (· ≤ ·)) : ℝ≥0 :=
  sSup {r | ∃ x y, x < y ∧ r = d x y / (steps x y : ℝ≥0)}

/-- The largest number of ordered steps per unit distance. -/
noncomputable def deltaInverse {S : Type u} [Finite S] [PartialOrder S]
    [Std.Total (α := S) (· ≤ ·)] [Nontrivial S] (d : Distance S)
    (_hd : IsOrderedSemimetricSpace d (· ≤ ·)) : ℝ≥0 :=
  sSup {r | ∃ x y, x < y ∧ r = (steps x y : ℝ≥0) / d x y}

/-- The paper’s precision-dependent obstruction threshold Δδμ+Δ. -/
noncomputable def threshold {S : Type u} [Finite S] [PartialOrder S]
    [Std.Total (α := S) (· ≤ ·)] [Nontrivial S] (d : Distance S)
    (hd : IsOrderedSemimetricSpace d (· ≤ ·)) (μ : ℝ≥0) : ℝ≥0 := deltaUpper d hd * deltaInverse d hd * μ + deltaUpper d hd

end Lax544225.PrecisionGaps
end
