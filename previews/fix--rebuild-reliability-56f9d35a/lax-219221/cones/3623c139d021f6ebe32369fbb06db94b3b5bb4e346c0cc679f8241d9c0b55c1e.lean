-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.Ring.Int
import Mathlib.Analysis.Convex.Independent
import Mathlib.Analysis.Convex.Topology
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.LinearAlgebra.AffineSpace.FiniteDimensional
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Ring
import Mathlib.Topology.Algebra.Order.Field
import Mathlib.Topology.Order.OrderClosed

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

-- Lax219221.LatticePolygons
section
namespace Lax219221.LatticePolygons

open Lax219221.PointSets

/-- A lattice point as a point of the plane. -/
noncomputable def lp (A : ℤ × ℤ) : Plane := !₂[(A.1 : ℝ), (A.2 : ℝ)]

end Lax219221.LatticePolygons
end

-- Lax219221.Signatures
section
namespace Lax219221.Signatures
end Lax219221.Signatures
end

-- Lax219221.Position
section
namespace Lax219221.Position
end Lax219221.Position
end

-- Lax219221.PerturbedGrid
section
namespace Lax219221.PerturbedGrid

open Lax219221.PointSets Lax219221.Signatures Lax219221.Position Lax219221.LatticePolygons

open Filter Topology

/-- The grid with `K` columns and `L` rows. -/
noncomputable def grid (K L : ℕ) : Finset (ℤ × ℤ) :=
  Finset.Ico 0 (K : ℤ) ×ˢ Finset.Ico 0 (L : ℤ)

end Lax219221.PerturbedGrid
end

-- Lax219221.GridLowerBounds
section
namespace Lax219221.GridLowerBounds

open Lax219221.PointSets Lax219221.LatticePolygons Lax219221.PerturbedGrid

/-- `Q` is a small perturbation of the `m × m` grid. -/
def IsSmallPerturbation (m : ℕ) (Q : Finset Plane) : Prop :=
  GeneralPosition Q ∧ ∃ π : ℤ × ℤ → Plane,
    (∀ A ∈ grid m m, dist (π A) (lp A) < 1 / (10 * (m : ℝ))) ∧ Q = (grid m m).image π

/-- The lower bounds for the numbers of `3`-holes, `5`-holes and `6`-holes. -/
axiom numHoles_ge {η : ℝ} (hη : 0 < η) : ∃ m₀ : ℕ, ∀ m ≥ m₀, ∀ Q : Finset Plane,
  IsSmallPerturbation m Q →
    (1.43 - η) * (m : ℝ) ^ 4 ≤ numHoles 3 Q ∧ (0.43 - η) * (m : ℝ) ^ 4 ≤ numHoles 5 Q ∧
      (2 / 10 ^ 5 - η) * (m : ℝ) ^ 4 ≤ numHoles 6 Q

end Lax219221.GridLowerBounds
end
