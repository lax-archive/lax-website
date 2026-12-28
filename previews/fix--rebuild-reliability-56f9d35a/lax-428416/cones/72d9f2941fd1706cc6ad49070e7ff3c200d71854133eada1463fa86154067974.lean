-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Category.ModuleCat.Abelian
import Mathlib.Algebra.Category.ModuleCat.Colimits
import Mathlib.Algebra.Homology.EulerCharacteristic
import Mathlib.AlgebraicTopology.SingularHomology.Basic
import Mathlib.Analysis.Analytic.Order
import Mathlib.Analysis.Calculus.ContDiff.Comp
import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.Calculus.FDeriv.Pow
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.InnerProductSpace.Projection.FiniteDimensional
import Mathlib.Analysis.Normed.Module.Normalize
import Mathlib.MeasureTheory.Function.Jacobian
import Mathlib.MeasureTheory.Measure.Haar.InnerProductSpace
import Mathlib.Topology.FiberBundle.IsHomeomorphicTrivialBundle
import Mathlib.Topology.Homotopy.Equiv
import Mathlib.Topology.MetricSpace.HausdorffDistance

-- Lax428416.Trajectory
section
namespace Lax428416.Trajectory
end Lax428416.Trajectory
end

-- Lax428416.AnalyticStratification
section
namespace Lax428416.AnalyticStratification

open Filter

open scoped Topology

axiom normal_crossings_lift {E : Type*} [NormedAddCommGroup E] [NormedSpace ℂ E]
    (m : ℕ) (y w : E) (g p : ℂ × E → ℂ) (q : E → ℂ)
    (hg : ContDiffAt ℂ 1 g (0, y)) (unit : g (0, y) ≠ 0)
    (hq : ContDiffAt ℂ 1 q y) (parallel : ∀ᶠ z in 𝓝 y, fderiv ℂ q z w = 0)
    (fac : p =ᶠ[𝓝 (0, y)] fun z => z.1 ^ (m+1) * g z * q z.2) :
    ∃ V : ℂ × E → ℂ × E, ContinuousAt V (0, y) ∧ V (0, y) = (0, w) ∧
      ∀ᶠ z in 𝓝 (0, y), fderiv ℂ p z (V z) = 0

open Trajectory Set

end Lax428416.AnalyticStratification
end
