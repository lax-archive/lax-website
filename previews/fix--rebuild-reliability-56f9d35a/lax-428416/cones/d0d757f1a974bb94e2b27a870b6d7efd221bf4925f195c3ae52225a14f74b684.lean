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
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.InnerProductSpace.Projection.FiniteDimensional
import Mathlib.Analysis.Normed.Module.Normalize
import Mathlib.Topology.FiberBundle.IsHomeomorphicTrivialBundle
import Mathlib.Topology.Homotopy.Equiv
import Mathlib.Topology.Instances.Sign
import Mathlib.Topology.MetricSpace.HausdorffDistance

-- Lax428416.AnalyticCurveSelection
section
namespace Lax428416.AnalyticCurveSelection

open Set Filter

open scoped Topology

variable {E F : Type} [NormedAddCommGroup E] [NormedSpace ℝ E]
    [NormedAddCommGroup F] [NormedSpace ℝ F]

/-- An analytic arc based at a point and entering a specified set on the
positive side. Applying this definition to a punctured set forces motion. -/
def HasAnalyticArcAt (s : Set E) (x : E) : Prop :=
  ∃ γ : ℝ → E, AnalyticAt ℝ γ 0 ∧ γ 0 = x ∧ ∀ᶠ t in 𝓝[>] (0 : ℝ), γ t ∈ s

/-- The test functions for the sign locus are locally zero or products of
powers of regular analytic parameters and a nonvanishing continuous function. -/
def HasNormalCrossingSignsAt (D : Set E) (a : E) : Prop :=
  ∃ (m k : ℕ) (p : E → Fin m → ℝ) (f : Fin k → E → ℝ) (P : (Fin k → SignType) → Prop),
    AnalyticAt ℝ p a ∧ Function.Surjective (fderiv ℝ p a) ∧
    (∀ j, (∀ᶠ y in 𝓝 a, f j y = 0) ∨ ∃ (d : Fin m → ℕ) (u : E → ℝ),
      ContinuousAt u a ∧ u a ≠ 0 ∧ ∀ᶠ y in 𝓝 a, f j y = u y * ∏ i, p y i ^ d i) ∧
    ∀ᶠ y in 𝓝 a, y ∈ D ↔ P (fun j => SignType.sign (f j y))

axiom analytic_arc_of_proper_resolution {M Y : Type} [TopologicalSpace M] [TopologicalSpace Y]
    (π : M → Y) (proper : IsProperMap π) (j : Y → F) (s : Set Y) (x : Y)
    (covers : ∀ᶠ y in 𝓝 x, y ∈ s → y ∈ range π) (accum : x ∈ closure s)
    (charts : ∀ q ∈ closure (π ⁻¹' s), π q = x →
      ∃ (d : ℕ) (c : OpenPartialHomeomorph M (EuclideanSpace ℝ (Fin d))),
        q ∈ c.source ∧ AnalyticAt ℝ (j ∘ π ∘ c.symm) (c q) ∧
        HasNormalCrossingSignsAt ((π ∘ c.symm) ⁻¹' s) (c q)) :
    HasAnalyticArcAt (j '' s) (j x)

end Lax428416.AnalyticCurveSelection
end
