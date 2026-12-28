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

/-- Surjectivity of the differential of a scalar parameter in a source chart. -/
def ParameterSubmersion {X ι : Type*} [TopologicalSpace X] {d : ι → ℕ}
    (c : (i : ι) → OpenPartialHomeomorph X (Point ℂ (d i))) (p : X → ℂ) (x : X) : Prop :=
  ∃ i, x ∈ (c i).source ∧ Function.Surjective (fderiv ℂ (p ∘ (c i).symm) (c i x))

/-- A differentiable arc in a piece of a stratified space, including one-sided
derivatives at its endpoints. Finite chains allow piecewise differentiable paths. -/
def ChartArc {X ι : Type*} [TopologicalSpace X] {d : ι → ℕ}
    (c : (i : ι) → OpenPartialHomeomorph X (Point ℂ (d i))) (A : Set X) (x y : X) : Prop :=
  ∃ γ : ℝ → X, γ 0 = x ∧ γ 1 = y ∧ ContinuousOn γ (Icc 0 1) ∧ MapsTo γ (Icc 0 1) A ∧
    ∀ t ∈ Icc 0 1, ∀ i, γ t ∈ (c i).source → DifferentiableWithinAt ℝ (c i ∘ γ) (Icc 0 1) t

axiom punctured_submersion_of_critical_strata {X ι J : Type*} [TopologicalSpace X]
    [Finite J] {d : ι → ℕ} (c : (i : ι) → OpenPartialHomeomorph X (Point ℂ (d i)))
    (cover : ∀ x, ∃ i, x ∈ (c i).source) (p : X → ℂ)
    (diff : ∀ i, DifferentiableOn ℂ (p ∘ (c i).symm) (c i).target)
    (A : J → Set X) (critical : {x | ¬ParameterSubmersion c p x} = ⋃ j, A j)
    (connected : ∀ j, ∀ x ∈ A j, ∀ y ∈ A j, Relation.EqvGen (ChartArc c (A j)) x y) :
    (p '' {x | ¬ParameterSubmersion c p x}).Finite ∧
      ∃ ε : ℝ, 0 < ε ∧ ∀ x, p x ≠ 0 → ‖p x‖ < ε → ParameterSubmersion c p x

end Lax428416.AnalyticStratification
end
