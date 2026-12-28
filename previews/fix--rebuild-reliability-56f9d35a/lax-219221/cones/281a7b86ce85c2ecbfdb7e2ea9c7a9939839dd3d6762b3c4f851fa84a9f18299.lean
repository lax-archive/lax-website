-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Convex.Independent
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.LinearAlgebra.AffineSpace.FiniteDimensional

-- Lax219221.PointSets
section
namespace Lax219221.PointSets

/-- The Euclidean plane. -/
abbrev Plane : Type := EuclideanSpace ℝ (Fin 2)

/-- `P` is in general position: no three points of `P` lie on a line. -/
def GeneralPosition (P : Finset Plane) : Prop :=
  ∀ a ∈ P, ∀ b ∈ P, ∀ c ∈ P, a ≠ b → a ≠ c → b ≠ c →
    ¬ Collinear ℝ ({a, b, c} : Set Plane)

/-- `H` is a `k`-hole of `P`: it consists of `k` points of `P` in convex position, and its convex
hull contains no other point of `P`. -/
def IsHole (k : ℕ) (P H : Finset Plane) : Prop :=
  H ⊆ P ∧ H.card = k ∧ ConvexIndependent ℝ (fun p : H => (p : Plane)) ∧
    ∀ p ∈ P, p ∈ convexHull ℝ (H : Set Plane) → p ∈ H

open Classical in
/-- The number `X_k(P)` of `k`-holes of `P`. -/
noncomputable def numHoles (k : ℕ) (P : Finset Plane) : ℕ :=
  (P.powerset.filter (IsHole k P)).card

end Lax219221.PointSets
end

-- Lax219221.HoleNumbers
section
namespace Lax219221.HoleNumbers

open Lax219221.PointSets

/-- `h_k(n)`: the smallest number of `k`-holes of a set of `n` points in general position. -/
noncomputable def h (k n : ℕ) : ℕ :=
  sInf {m | ∃ P : Finset Plane, GeneralPosition P ∧ P.card = n ∧ numHoles k P = m}

end Lax219221.HoleNumbers
end

-- Lax219221.HoleNumberBounds
section
namespace Lax219221.HoleNumberBounds

open Lax219221.HoleNumbers

/-- The upper bounds for `h_3(n)`, `h_4(n)`, `h_5(n)` and `h_6(n)`. -/
axiom h_le : ∃ N : ℕ, ∀ n ≥ N,
  (h 3 n : ℝ) ≤ 1.6015 * (n : ℝ) ^ 2 ∧ (h 4 n : ℝ) ≤ 1.8923 * (n : ℝ) ^ 2 ∧
    (h 5 n : ℝ) ≤ 0.9801 * (n : ℝ) ^ 2 ∧ (h 6 n : ℝ) ≤ 0.1894 * (n : ℝ) ^ 2

end Lax219221.HoleNumberBounds
end
