-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Convex.Independent
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.LinearAlgebra.AffineSpace.FiniteDimensional
import Mathlib.Topology.MetricSpace.Infsep

-- Lax363997.PointSets
section
namespace Lax363997.PointSets

/-- The Euclidean plane. -/
abbrev Plane : Type := EuclideanSpace ℝ (Fin 2)

/-- The diameter of a point set: the largest distance between two of its points. -/
noncomputable def diam (Q : Finset Plane) : ℝ :=
  Metric.diam (Q : Set Plane)

/-- The smallest distance between two different points of a point set. -/
noncomputable def minDist (Q : Finset Plane) : ℝ :=
  Set.infsep (Q : Set Plane)

/-- The spread of a point set. -/
noncomputable def spread (Q : Finset Plane) : ℝ :=
  diam Q / minDist Q

/-- A set of `n` points is `α`-dense if its spread is at most `α √n`. -/
def IsDense (α : ℝ) (P : Finset Plane) : Prop :=
  spread P ≤ α * √P.card

end Lax363997.PointSets
end
