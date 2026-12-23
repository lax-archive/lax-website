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
end Lax219221.HoleNumbers
end

-- Lax219221.RemovingPoints
section
namespace Lax219221.RemovingPoints

open Lax219221.PointSets Lax219221.HoleNumbers

/-- Every set of `n + d` points in general position has a subset of `n` points with at most as
many `k`-holes, for every `k`. -/
axiom exists_subset (d : ℕ) {P : Finset Plane} (hP : GeneralPosition P) {n : ℕ}
    (h : P.card = n + d) :
    ∃ Q ⊆ P, GeneralPosition Q ∧ Q.card = n ∧ ∀ k, numHoles k Q ≤ numHoles k P

end Lax219221.RemovingPoints
end
