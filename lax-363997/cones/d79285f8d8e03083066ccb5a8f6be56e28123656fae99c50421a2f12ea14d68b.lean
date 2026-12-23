-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Convex.Independent
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.LinearAlgebra.AffineSpace.FiniteDimensional
import Mathlib.MeasureTheory.Integral.IntervalIntegral.Basic
import Mathlib.Topology.MetricSpace.Infsep

-- Lax363997.PointSets
section
namespace Lax363997.PointSets

/-- The Euclidean plane. -/
abbrev Plane : Type := EuclideanSpace ℝ (Fin 2)

end Lax363997.PointSets
end

-- Lax363997.RandomDirections
section
namespace Lax363997.RandomDirections

open Lax363997.PointSets Real

/-- The unit vector `(cos φ, sin φ)`. -/
noncomputable def direction (φ : ℝ) : Plane := !₂[cos φ, sin φ]

end Lax363997.RandomDirections
end
