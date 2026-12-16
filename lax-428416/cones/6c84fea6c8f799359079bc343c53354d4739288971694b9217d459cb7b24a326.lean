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

/-- Near the center, the function is a homogeneous function times a continuous
unit. A monomial in centered coordinates is one example. -/
def HasHomogeneousFactorAt (f : E → ℝ) (a : E) : Prop :=
  ∃ (d : ℕ) (H u : E → ℝ), (∀ (t : ℝ), 0 < t → ∀ v, H (t • v) = t ^ d * H v) ∧
    ContinuousAt u a ∧ u a ≠ 0 ∧ ∀ᶠ y in 𝓝 a, f y = H (y - a) * u y

/-- An analytic arc based at a point and entering a specified set on the
positive side. Applying this definition to a punctured set forces motion. -/
def HasAnalyticArcAt (s : Set E) (x : E) : Prop :=
  ∃ γ : ℝ → E, AnalyticAt ℝ γ 0 ∧ γ 0 = x ∧ ∀ᶠ t in 𝓝[>] (0 : ℝ), γ t ∈ s

axiom analytic_arc_of_homogeneous_signs {k : ℕ} (a : E) (s : Set E)
    (f : Fin k → E → ℝ) (P : (Fin k → SignType) → Prop)
    (factors : ∀ i, HasHomogeneousFactorAt (f i) a)
    (signs : ∀ᶠ y in 𝓝 a, y ∈ s ↔ P (fun i => SignType.sign (f i y)))
    (accum : a ∈ closure s) : HasAnalyticArcAt s a

end Lax428416.AnalyticCurveSelection
end
