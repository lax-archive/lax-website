-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.NNReal.Basic
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Data.Set.Lattice
import Mathlib.Logic.Relation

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

-- Lax544225.Decomposition
section
universe u

namespace Lax544225.Decomposition

open scoped NNReal

open SemimetricSpace Balls

/-- A finite chain of overlap steps between members of D, allowing zero steps. -/
def Chain {S : Type u} (D : Set (Set S)) (A B : Set S) : Prop :=
  A ∈ D ∧ B ∈ D ∧
    Relation.ReflTransGen (fun C E => C ∈ D ∧ E ∈ D ∧ (C ∩ E).Nonempty) A B

/-- A finite family of nonempty μ-closed pieces connected by overlaps. -/
def IsDecomposition {S : Type u} (d : Distance S) (hd : IsSemimetricSpace d)
    (D : Set (Set S)) (μ : ℝ≥0) : Prop :=
  D.Finite ∧ (∀ A ∈ D, A.Nonempty) ∧
    (∀ A ∈ D, ∀ x ∈ A, ball d hd x μ ⊆ A) ∧
    (∀ x y, ∃ A ∈ D, ∃ B ∈ D, x ∈ A ∧ y ∈ B ∧
      Chain D A B)

end Lax544225.Decomposition
end
