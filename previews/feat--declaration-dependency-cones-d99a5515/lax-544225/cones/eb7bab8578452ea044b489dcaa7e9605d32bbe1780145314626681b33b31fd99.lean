-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fin.Basic
import Mathlib.Data.NNReal.Basic
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Data.Set.Lattice
import Mathlib.Data.Setoid.Partition
import Mathlib.Order.Cover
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

-- Lax544225.Balls
section
universe u

namespace Lax544225.Balls

open scoped NNReal

open SemimetricSpace

/-- The closed ε-ball centered at the paper’s point x*. -/
def ball {S : Type u} (d : Distance S) (_hd : IsSemimetricSpace d)
    (x_star : S) (ε : ℝ≥0) : Set S :=
  {x | d x x_star ≤ ε}

/-- The union of closed r-balls with centers in A. -/
def unionOfBalls {S : Type u} (d : Distance S) (hd : IsSemimetricSpace d)
    (A : Set S) (r : ℝ≥0) : Set S :=
  {y | ∃ x ∈ A, y ∈ ball d hd x r}

end Lax544225.Balls
end

-- Lax544225.Boundary
section
universe u

namespace Lax544225.Boundary

open scoped NNReal

open SemimetricSpace Balls

/-- Consecutive points in a linear order. -/
abbrev Successor {S : Type u} [LinearOrder S] (x y : S) : Prop :=
  CovBy x y

/-- Points of S' adjacent to its complement in the ambient order. -/
def boundary {S : Type u} [LinearOrder S] (S' : Set S) : Set S :=
  {x | x ∈ S' ∧ ∃ y ∈ S'ᶜ, Successor x y ∨ Successor y x}

end Lax544225.Boundary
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

-- Lax544225.Classifier
section
namespace Lax544225
end Lax544225

namespace Lax544225.Classifier
end Lax544225.Classifier

namespace Lax544225.Classifier.Classifier
end Lax544225.Classifier.Classifier
end

-- Lax544225.Partitions
section
universe u

namespace Lax544225.Partitions

open Classifier

/-- A finite partition into nonempty parts with unique membership for every input. -/
def IsPartition {S : Type u} (P : Set (Set S)) : Prop :=
  P.Finite ∧ Setoid.IsPartition P

/-- The partition consisting of the whole carrier as its only part. -/
def IsTrivial {S : Type u} (P : Set (Set S)) : Prop := P = {Set.univ}

end Lax544225.Partitions
end

-- Lax544225.PartitionRobustness
section
universe u

namespace Lax544225.PartitionRobustness

open scoped NNReal

open SemimetricSpace Partitions Balls

/-- Coverage by monochromatic balls whose centers are μ-close to the input. -/
def MuEpsilonRobustPartition {S : Type u} (d : Distance S) (hd : IsSemimetricSpace d)
    (P : Set (Set S)) (_hP : IsPartition P) (μ : ℝ≥0) (ε : ℝ>0) : Prop :=
  ∀ x, ∃ x', x' ∈ ball d hd x μ ∧ ∃ A ∈ P, x ∈ A ∧ ball d hd x' ε ⊆ A

/-- Every robust finite partition of the carrier has only the whole carrier as a part. -/
def OnlyTrivial {S : Type u} (d : Distance S) (hd : IsSemimetricSpace d) (μ : ℝ≥0) (ε : ℝ>0) : Prop :=
  ∀ P (hP : IsPartition P), MuEpsilonRobustPartition d hd P hP μ ε → IsTrivial P

end Lax544225.PartitionRobustness
end

-- Lax544225.BoundaryExistence
section
universe u

namespace Lax544225.BoundaryExistence

open scoped NNReal

open SemimetricSpace OrderedSemimetric PartitionRobustness Boundary Balls

/-- In a finite totally ordered semimetric space, only-trivial robustness is equivalent to opposite-boundary covering of every nonempty proper cut. -/
axiom corollary1 {S : Type u} [Finite S] [LinearOrder S] (d : Distance S)
    (hd : IsOrderedSemimetricSpace d (· ≤ ·)) (μ : ℝ≥0) (ε : ℝ>0) :
    OnlyTrivial d hd.1 μ ε ↔ (∀ S' : Set S, S'.Nonempty → S'ᶜ.Nonempty →
      ∃ x, (x ∈ S' ∧ ball d hd.1 x μ ∩ S' ⊆ unionOfBalls d hd.1 (boundary S'ᶜ) ε) ∨
        (x ∈ S'ᶜ ∧ ball d hd.1 x μ ∩ S'ᶜ ⊆ unionOfBalls d hd.1 (boundary S') ε))

end Lax544225.BoundaryExistence
end
