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
end Lax219221.PointSets
end

-- Lax219221.LatticePolygons
section
namespace Lax219221.LatticePolygons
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

/-- The condition `P δ ε ε'` holds if `δ > 0` is sufficiently small, `ε > 0` is sufficiently small
in terms of `δ`, and `ε' > 0` is sufficiently small in terms of `δ` and `ε`. -/
def ForSmall (P : ℝ → ℝ → ℝ → Prop) : Prop :=
  ∀ᶠ δ in 𝓝[>] (0 : ℝ), ∀ᶠ ε in 𝓝[>] (0 : ℝ), ∀ᶠ ε' in 𝓝[>] (0 : ℝ), P δ ε ε'

end Lax219221.PerturbedGrid
end
