-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Data.Finset.Lattice.Fold
import Mathlib.Data.List.GetD
import Mathlib.Data.NNReal.Basic
import Mathlib.Order.Defs.PartialOrder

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

-- Lax544225.SumProductSpace
section
namespace Lax544225.SumProductSpace
end Lax544225.SumProductSpace
end

-- Lax544225.MaximumProductSpace
section
namespace Lax544225.MaximumProductSpace
end Lax544225.MaximumProductSpace
end

-- Lax544225.ListSpaces
section
universe u

namespace Lax544225.ListSpaces

open scoped NNReal

open SemimetricSpace OrderedSemimetric

open scoped BigOperators

/-- Equal-length lists ordered coordinatewise; other lengths are incomparable. -/
def listLe {S : Type u} (le : S → S → Prop) (pad : S) (f g : List S) : Prop :=
  f.length = g.length ∧ ∀ i < f.length, le (f.getD i pad) (g.getD i pad)

/-- A positive penalty that distinguishes different list lengths. -/
def lengthPenalty {S : Type u} (f g : List S) : ℝ≥0 :=
  if f.length = g.length then 0 else 1

/-- Sum of padded coordinate distances, plus the length penalty. -/
noncomputable def sumDistance {S : Type u} (d : Distance S) (pad : S) : Distance (List S) :=
  fun f g => lengthPenalty f g +
    ∑ i ∈ Finset.range (max f.length g.length), d (f.getD i pad) (g.getD i pad)

/-- The sum-distance list extension is an ordered semimetric space. -/
axiom proposition1_sumList {S : Type u} (d : Distance S)
    (le : S → S → Prop) (hd : IsOrderedSemimetricSpace d le) (pad : S) :
    IsOrderedSemimetricSpace (sumDistance d pad) (listLe le pad)

end Lax544225.ListSpaces
end
