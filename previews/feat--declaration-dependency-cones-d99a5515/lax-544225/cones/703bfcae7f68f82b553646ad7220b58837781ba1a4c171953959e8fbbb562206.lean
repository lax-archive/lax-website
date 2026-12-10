-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fin.Basic
import Mathlib.Data.NNReal.Basic
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Data.Set.Lattice
import Mathlib.Data.Setoid.Partition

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

end Lax544225.Balls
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

-- Lax544225.Noncompositionality
section
namespace Lax544225.Noncompositionality

open scoped NNReal

open SemimetricSpace Partitions PartitionRobustness

/-- The nonempty subspace A admits only trivial (μ,ε)-robust partitions. -/
def OnlyTrivialOn {S : Type} (d : Distance S) (_hd : IsSemimetricSpace d)
    (A : Set S) (μ : ℝ≥0) (ε : ℝ>0) : Prop :=
  let dA : Distance A := fun x y => d x.val y.val
  ∃ hA : IsSemimetricSpace dA, OnlyTrivial dA hA μ ε

/-- Proposed restriction principle: local triviality forces every robust ambient
partition to contain the subset in a single part. Lemma 1 refutes this principle. -/
def RestrictionPrinciple : Prop :=
  ∀ (S : Type) (d : Distance S) (hd : IsSemimetricSpace d)
    (μ : ℝ≥0) (ε : ℝ>0) (S₁ : Set S)
    (_proper : S₁ᶜ.Nonempty)
    (_local : OnlyTrivialOn d hd S₁ μ ε)
    (P : Set (Set S)) (hP : IsPartition P)
    (_robust : MuEpsilonRobustPartition d hd P hP μ ε),
    ∃ Sᵢ ∈ P, S₁ ⊆ Sᵢ

/-- Proposed union principle: local triviality on two overlapping proper subsets
forces triviality on their union. Lemma 1 refutes this principle. -/
def UnionPrinciple : Prop :=
  ∀ (S : Type) (d : Distance S) (hd : IsSemimetricSpace d)
    (μ : ℝ≥0) (ε : ℝ>0) (S₁ S₂ : Set S)
    (_proper₁ : S₁ᶜ.Nonempty) (_proper₂ : S₂ᶜ.Nonempty)
    (_overlap : (S₁ ∩ S₂).Nonempty)
    (_cover : S₁ ∪ S₂ = Set.univ)
    (_local₁ : OnlyTrivialOn d hd S₁ μ ε)
    (_local₂ : OnlyTrivialOn d hd S₂ μ ε),
    OnlyTrivial d hd μ ε

/-- Neither the restriction principle nor the union principle holds in general. -/
axiom lemma1 : ¬ RestrictionPrinciple ∧ ¬ UnionPrinciple

end Lax544225.Noncompositionality
end
