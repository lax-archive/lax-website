-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Category.ModuleCat.Abelian
import Mathlib.Algebra.Category.ModuleCat.Colimits
import Mathlib.Algebra.Homology.EulerCharacteristic
import Mathlib.AlgebraicTopology.SingularHomology.Basic
import Mathlib.Analysis.Analytic.Order
import Mathlib.Analysis.Calculus.ContDiff.Operations
import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.Calculus.Implicit
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.InnerProductSpace.Projection.FiniteDimensional
import Mathlib.Analysis.Normed.Module.FiniteDimension
import Mathlib.Analysis.Normed.Module.Normalize
import Mathlib.Dynamics.Flow
import Mathlib.Topology.FiberBundle.IsHomeomorphicTrivialBundle
import Mathlib.Topology.Homotopy.Equiv
import Mathlib.Topology.Maps.Proper.Basic
import Mathlib.Topology.MetricSpace.HausdorffDistance

-- Lax428416.CoordinateFlows
section
namespace Lax428416.CoordinateFlows
end Lax428416.CoordinateFlows
end

-- Lax428416.Trajectory
section
namespace Lax428416.Trajectory

open Filter

open scoped Topology

abbrev Point (𝕜 : Type*) [RCLike 𝕜] (n : ℕ) := EuclideanSpace 𝕜 (Fin n)

variable {𝕜 : Type*} [RCLike 𝕜] {n : ℕ}

end Lax428416.Trajectory
end

-- Lax428416.MilnorFiber
section
namespace Lax428416.MilnorFiber

open Trajectory Filter

open scoped Topology

variable {n k : ℕ}

abbrev Family (n k : ℕ) := Point ℂ n × ℂ → Fin k → ℂ

end Lax428416.MilnorFiber
end

-- Lax428416.MilnorTube
section
namespace Lax428416.MilnorTube

open Trajectory MilnorFiber Set Metric Filter

open scoped Topology

abbrev Base := ℝ × ℂ

abbrev ClosedTotal {n k : ℕ} (F : Family n k) (U : Set Base) (b : ℝ) :=
  {z : U × closedBall (0 : Point ℂ n) b //
    ‖(z.2 : Point ℂ n)‖ ≤ z.1.val.1 ∧ F (z.2, z.1.val.2) = 0}

end Lax428416.MilnorTube
end

-- Lax428416.MilnorStratification
section
namespace Lax428416.MilnorStratification

open Trajectory MilnorFiber MilnorTube CoordinateFlows Set Metric Filter

open scoped Topology

def Boundary {n k : ℕ} (F : Family n k) (U : Set Base) (b : ℝ) : Set (ClosedTotal F U b) :=
  {z | ‖(z.val.2 : Point ℂ n)‖ = z.val.1.val.1}

end Lax428416.MilnorStratification
end
