-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Convex.Independent
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.LinearAlgebra.AffineSpace.FiniteDimensional
import Mathlib.Topology.Algebra.InfiniteSum.Real

-- Lax219221.Constants
section
namespace Lax219221.Constants
end Lax219221.Constants
end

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

-- Lax219221.FewHoles
section
namespace Lax219221.FewHoles

open Lax219221.PointSets Lax219221.Constants

/-- The same with rounded constants. -/
axiom exists_points_decimal : ∃ N : ℕ, ∀ n ≥ N, ∃ P : Finset Plane,
  GeneralPosition P ∧ P.card = n ∧
    (numHoles 3 P : ℝ) ≤ 1.6015 * (n : ℝ) ^ 2 ∧
    (numHoles 4 P : ℝ) ≤ 1.8923 * (n : ℝ) ^ 2 ∧
    (numHoles 5 P : ℝ) ≤ 0.9801 * (n : ℝ) ^ 2 ∧
    (numHoles 6 P : ℝ) ≤ 0.1894 * (n : ℝ) ^ 2 ∧
    ∀ k, 7 ≤ k → numHoles k P = 0

end Lax219221.FewHoles
end
