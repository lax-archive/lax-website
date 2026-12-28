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

open Filter

open scoped Topology

abbrev Point (𝕜 : Type*) [RCLike 𝕜] (n : ℕ) := EuclideanSpace 𝕜 (Fin n)

variable {𝕜 : Type*} [RCLike 𝕜] {n : ℕ}

end Lax428416.Trajectory
end

-- Lax428416.AnalyticStratification
section
namespace Lax428416.AnalyticStratification

open Filter

open scoped Topology

open Trajectory Set

/-- Critical points of a map in an equidimensional complex chart atlas. -/
def CriticalPoints {X ι : Type*} [TopologicalSpace X] {n : ℕ} (f : X → Point ℂ n)
    (c : ι → OpenPartialHomeomorph X (Point ℂ n)) : Set X :=
  {x | ¬ ∃ i, x ∈ (c i).source ∧ Function.Surjective (fderiv ℂ (f ∘ (c i).symm) (c i x))}

axiom proper_equidimensional_regular_values {X ι : Type*} [TopologicalSpace X]
    [Countable ι] {n : ℕ} (f : X → Point ℂ n) (proper : IsProperMap f)
    (c : ι → OpenPartialHomeomorph X (Point ℂ n)) (cover : ∀ x, ∃ i, x ∈ (c i).source)
    (hol : ∀ i, AnalyticOnNhd ℂ (f ∘ (c i).symm) (c i).target) :
    MeasureTheory.volume (f '' CriticalPoints f c) = 0 ∧
      IsOpen (f '' CriticalPoints f c)ᶜ ∧ Dense (f '' CriticalPoints f c)ᶜ

end Lax428416.AnalyticStratification
end
