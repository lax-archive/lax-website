-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fin.Basic
import Mathlib.Data.NNReal.Basic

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
