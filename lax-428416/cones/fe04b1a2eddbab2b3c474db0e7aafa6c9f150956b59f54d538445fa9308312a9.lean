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
import Mathlib.Analysis.Normed.Module.Basic
import Mathlib.Analysis.Normed.Module.FiniteDimension
import Mathlib.Dynamics.Flow
import Mathlib.Topology.FiberBundle.IsHomeomorphicTrivialBundle
import Mathlib.Topology.Homotopy.Equiv
import Mathlib.Topology.Maps.Proper.Basic
import Mathlib.Topology.MetricSpace.HausdorffDistance
import Mathlib.Topology.Piecewise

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

def fiber (F : Family n k) (δ : ℝ) (ε : ℂ) : Set (Point ℂ n) :=
  {x | x ∈ Metric.ball 0 δ ∧ F (x, ε) = 0}

end Lax428416.MilnorFiber
end

-- Lax428416.MilnorTube
section
namespace Lax428416.MilnorTube

open Trajectory MilnorFiber Set Metric Filter

open scoped Topology

abbrev Base := ℝ × ℂ

def Total {n k : ℕ} (F : Family n k) (U : Set Base) :=
  {z : U × Point ℂ n // z.2 ∈ fiber F z.1.val.1 z.1.val.2}

def projection {n k : ℕ} (F : Family n k) (U : Set Base) (z : Total F U) : U := z.val.1

end Lax428416.MilnorTube
end

-- Lax428416.ModificationDescent
section
namespace Lax428416.ModificationDescent
end Lax428416.ModificationDescent
end

-- Lax428416.FiberDescent
section
namespace Lax428416.FiberDescent

open Set Trajectory MilnorFiber MilnorTube ModificationDescent CoordinateFlows

/-- The parameter fiber as a closed slice of the total open-ball family on U. -/
def slice {n k : ℕ} (F : Family n k) (U : Set Base) (q : U) : Set (Total F U) := {w | projection F U w = q}

end Lax428416.FiberDescent
end
