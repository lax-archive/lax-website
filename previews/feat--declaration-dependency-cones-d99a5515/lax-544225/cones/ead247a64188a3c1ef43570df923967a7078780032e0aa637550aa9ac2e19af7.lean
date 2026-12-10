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

end Lax544225.SemimetricSpace
end

-- Lax544225.EpsilonRobustness
section
namespace Lax544225.EpsilonRobustness
end Lax544225.EpsilonRobustness
end

-- Lax544225.Balls
section
namespace Lax544225.Balls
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
namespace Lax544225.PartitionRobustness
end Lax544225.PartitionRobustness
end

-- Lax544225.ClassifierPartitionEquivalence
section
universe u

namespace Lax544225.ClassifierPartitionEquivalence

open scoped NNReal

open Classifier SemimetricSpace Partitions EpsilonRobustness PartitionRobustness

/-- The label classes of every classifier form a valid finite partition. -/
axiom classifierInducedPartition_isPartition {S : Type u} {n : ℕ}
    (c : Classifier S n) : IsPartition (classifierInducedPartition c)

end Lax544225.ClassifierPartitionEquivalence
end
