-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fin.Basic
import Mathlib.Data.NNReal.Basic
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Data.Set.Lattice
import Mathlib.Data.Setoid.Partition

-- Lax544225.Classifier
section
universe u

namespace Lax544225.Classifier

/-- A total classifier in which every label occurs. -/
structure Classifier (S : Type u) (n : ℕ) where
  /-- The label assigned to each input. -/
  label : S → Fin n
  /-- Every class has a representative. -/
  surjective : Function.Surjective label

end Lax544225.Classifier
end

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

-- Lax544225.EpsilonRobustness
section
universe u

namespace Lax544225.EpsilonRobustness

open scoped NNReal

open Classifier SemimetricSpace

/-- Local robustness at the paper’s reference point x*. -/
def LocallyEpsilonRobust {S : Type u} {n : ℕ} (d : Distance S) (_hd : IsSemimetricSpace d)
    (c : Classifier S n) (ε : ℝ>0) (x_star : S) : Prop :=
  ∀ x, d x x_star ≤ ε → c.label x = c.label x_star

/-- (μ,ε)-robustness: each input is μ-close to a same-label locally ε-robust input. -/
def MuEpsilonRobustClassifier {S : Type u} {n : ℕ} (d : Distance S) (hd : IsSemimetricSpace d)
    (c : Classifier S n) (μ : ℝ≥0) (ε : ℝ>0) : Prop :=
  ∀ x, ∃ x', d x x' ≤ μ ∧ c.label x = c.label x' ∧ LocallyEpsilonRobust d hd c ε x'

end Lax544225.EpsilonRobustness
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

end Lax544225.Balls
end

-- Lax544225.Partitions
section
universe u

namespace Lax544225.Partitions

open Classifier

/-- A finite partition into nonempty parts with unique membership for every input. -/
def IsPartition {S : Type u} (P : Set (Set S)) : Prop :=
  P.Finite ∧ Setoid.IsPartition P

/-- The part assigned a particular classifier label. -/
def classSet {S : Type u} {n : ℕ} (c : Classifier S n) (i : Fin n) : Set S :=
  {x | c.label x = i}

/-- The partition formed by all classes of the classifier. -/
def classifierInducedPartition {S : Type u} {n : ℕ} (c : Classifier S n) : Set (Set S) :=
  Set.range (classSet c)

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

end Lax544225.PartitionRobustness
end

-- Lax544225.ClassifierPartitionEquivalence
section
universe u

namespace Lax544225.ClassifierPartitionEquivalence

open scoped NNReal

open Classifier SemimetricSpace Partitions EpsilonRobustness PartitionRobustness

/-- Classifier robustness is equivalent to robustness of the induced partition. -/
axiom muEpsilonRobust_iff {S : Type u} {n : ℕ} (d : Distance S)
    (hd : IsSemimetricSpace d) (c : Classifier S n)
    (hP : IsPartition (classifierInducedPartition c)) (μ : ℝ≥0) (ε : ℝ>0) :
    MuEpsilonRobustClassifier d hd c μ ε ↔
      MuEpsilonRobustPartition d hd (classifierInducedPartition c) hP μ ε

end Lax544225.ClassifierPartitionEquivalence
end
