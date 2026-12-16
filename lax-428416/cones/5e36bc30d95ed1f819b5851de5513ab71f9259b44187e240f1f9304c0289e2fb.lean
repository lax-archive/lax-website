-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Category.ModuleCat.Abelian
import Mathlib.Algebra.Category.ModuleCat.Colimits
import Mathlib.Algebra.Homology.EulerCharacteristic
import Mathlib.AlgebraicTopology.SingularHomology.Basic
import Mathlib.Analysis.Analytic.IsolatedZeros
import Mathlib.Analysis.Analytic.Order
import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.InnerProductSpace.Projection.FiniteDimensional
import Mathlib.Analysis.Normed.Module.Normalize
import Mathlib.Topology.FiberBundle.IsHomeomorphicTrivialBundle
import Mathlib.Topology.Homotopy.Equiv
import Mathlib.Topology.Instances.Sign
import Mathlib.Topology.MetricSpace.HausdorffDistance

-- Lax428416.Trajectory
section
namespace Lax428416.Trajectory
end Lax428416.Trajectory
end

-- Lax428416.AnalyticCurveSelection
section
namespace Lax428416.AnalyticCurveSelection
end Lax428416.AnalyticCurveSelection
end

-- Lax428416.NormalIncidence
section
namespace Lax428416.NormalIncidence

open Set Filter Metric Trajectory AnalyticCurveSelection

open scoped Topology

variable {E B : Type} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
    [NormedAddCommGroup B] [InnerProductSpace ℝ B] [FiniteDimensional ℝ B]

def Incidence (S : Set E) (A : E → E →L[ℝ] B) (ε : ℝ) : Set (E × B) :=
  {p | let w := (A p.1).adjoint p.2
       p.1 ∈ S ∧ 0 < ‖p.1‖ ^ 2 ∧ ‖p.2‖ ^ 2 = 1 ∧ 0 < ‖w‖ ^ 2 ∧
         ε ^ 2 * ‖p.1‖ ^ 2 * ‖w‖ ^ 2 ≤ (inner ℝ p.1 w) ^ 2}

axiom analytic_incidence_tests (S : Set E) (A : E → E →L[ℝ] B) (ε : ℝ) (p : E × B)
    (analytic : AnalyticAt ℝ A p.1) :
    ∃ h : E × B → ℝ × ℝ × ℝ × ℝ, AnalyticAt ℝ h p ∧ ∀ y, y ∈ Incidence S A ε ↔
      y.1 ∈ S ∧ 0 < (h y).1 ∧ (h y).2.1 = 0 ∧ 0 < (h y).2.2.1 ∧ 0 ≤ (h y).2.2.2

end Lax428416.NormalIncidence
end
