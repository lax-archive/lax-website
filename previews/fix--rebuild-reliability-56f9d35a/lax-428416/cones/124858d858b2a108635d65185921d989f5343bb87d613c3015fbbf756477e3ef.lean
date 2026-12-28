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

axiom analytic_arc_of_compact_lift {m : ℕ} (π : Fin m → E → F) (K D : Fin m → Set E) (s : Set F) (x : F)
    (compact : ∀ i, IsCompact (K i)) (cont : ∀ i, ContinuousOn (π i) (K i))
    (covers : ∀ᶠ y in 𝓝 x, y ∈ s → ∃ i, y ∈ π i '' (K i ∩ D i))
    (maps : ∀ i, MapsTo (π i) (D i) s) (accum : x ∈ closure s)
    (charts : ∀ i a, a ∈ K i ∩ closure (D i) → π i a = x → AnalyticAt ℝ (π i) a ∧
      ∃ (k : ℕ) (f : Fin k → E → ℝ) (P : (Fin k → SignType) → Prop),
        (∀ j, HasHomogeneousFactorAt (f j) a) ∧
        ∀ᶠ y in 𝓝 a, y ∈ D i ↔ P (fun j => SignType.sign (f j y))) :
    HasAnalyticArcAt s x

end Lax428416.AnalyticCurveSelection
end
