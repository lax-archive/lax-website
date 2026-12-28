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

open Real

/-- `p = 3 / π²`. -/
noncomputable def p : ℝ := 3 / π ^ 2

/-- The sum `β` of `2^(-⌊log₂ z⌋) / z²` over the odd numbers `z = 2 k + 3 ≥ 3`. -/
noncomputable def beta : ℝ :=
  ∑' k : ℕ, (1 / 2 : ℝ) ^ Nat.log 2 (2 * k + 3) / ((2 * k + 3 : ℕ) : ℝ) ^ 2

/-- The sum `γ` of `4^(-⌊log₂ z⌋) / z²` over the odd numbers `z = 2 k + 3 ≥ 3`. -/
noncomputable def gamma : ℝ :=
  ∑' k : ℕ, (1 / 4 : ℝ) ^ Nat.log 2 (2 * k + 3) / ((2 * k + 3 : ℕ) : ℝ) ^ 2

/-- The constant `c_3`. -/
noncomputable def c3 : ℝ := 5 / 3 + (2 + √3) / 27 - p * (259 / 648 + 32 / 9 * beta)

/-- The constant `c_6`. -/
noncomputable def c6 : ℝ :=
  1 / 4 + (2 + √3) / 54 - p * (260869 / 793800 + 32 / 9 * beta - 16 / 3 * gamma)

/-- The constant `c_4`. -/
noncomputable def c4 : ℝ := 2 * c3 + c6 - 3 / 2

/-- The constant `c_5`. -/
noncomputable def c5 : ℝ := c3 + 2 * c6 - 1

/-- The constants `c_k` for `k = 3, 4, 5, 6`. -/
noncomputable def c : ℕ → ℝ
  | 3 => c3
  | 4 => c4
  | 5 => c5
  | 6 => c6
  | _ => 0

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

/-- Sets with at most `(c_k + ε) n²` `k`-holes, for `k = 3, 4, 5, 6` at the same time, and without
larger holes. -/
axiom exists_points {ε : ℝ} (hε : 0 < ε) : ∃ N : ℕ, ∀ n ≥ N, ∃ P : Finset Plane,
  GeneralPosition P ∧ P.card = n ∧
    (∀ k, 3 ≤ k → k ≤ 6 → (numHoles k P : ℝ) ≤ (c k + ε) * (n : ℝ) ^ 2) ∧
    ∀ k, 7 ≤ k → numHoles k P = 0

end Lax219221.FewHoles
end
