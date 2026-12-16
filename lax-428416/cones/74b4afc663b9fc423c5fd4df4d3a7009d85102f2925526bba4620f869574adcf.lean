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

/-- The test functions for the sign locus are locally zero or products of
powers of regular analytic parameters and a nonvanishing continuous function. -/
def HasNormalCrossingSignsAt (D : Set E) (a : E) : Prop :=
  ∃ (m k : ℕ) (p : E → Fin m → ℝ) (f : Fin k → E → ℝ) (P : (Fin k → SignType) → Prop),
    AnalyticAt ℝ p a ∧ Function.Surjective (fderiv ℝ p a) ∧
    (∀ j, (∀ᶠ y in 𝓝 a, f j y = 0) ∨ ∃ (d : Fin m → ℕ) (u : E → ℝ),
      ContinuousAt u a ∧ u a ≠ 0 ∧ ∀ᶠ y in 𝓝 a, f j y = u y * ∏ i, p y i ^ d i) ∧
    ∀ᶠ y in 𝓝 a, y ∈ D ↔ P (fun j => SignType.sign (f j y))

/-- A finite family of parametrizations covers the locus near the base point.
On each compact representative above that point, the pulled-back locus is
specified by normal-crossing sign tests. -/
def HasCompactSignResolutionAt (s : Set F) (x : F) : Prop :=
  ∃ (d m : ℕ) (π : Fin m → (Fin d → ℝ) → F) (K D : Fin m → Set (Fin d → ℝ)),
    (∀ i, IsCompact (K i)) ∧ (∀ i, ContinuousOn (π i) (K i)) ∧
    (∀ᶠ y in 𝓝 x, y ∈ s → ∃ i, y ∈ π i '' (K i ∩ D i)) ∧
    (∀ i, MapsTo (π i) (D i) s) ∧
    ∀ i a, a ∈ K i ∩ closure (D i) → π i a = x →
      AnalyticAt ℝ (π i) a ∧ HasNormalCrossingSignsAt (D i) a

end Lax428416.AnalyticCurveSelection
end
