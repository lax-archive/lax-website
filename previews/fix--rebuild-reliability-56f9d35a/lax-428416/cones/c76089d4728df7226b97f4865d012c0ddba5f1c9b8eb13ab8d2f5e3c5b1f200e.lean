-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Calculus.InverseFunctionTheorem.ContDiff
import Mathlib.Analysis.InnerProductSpace.Calculus
import Mathlib.Analysis.Normed.Module.FiniteDimension
import Mathlib.Analysis.Normed.Module.Normalize

-- Lax428416.ControlTubes
section
namespace Lax428416.ControlTubes

open scoped ContDiff Topology

axiom relative_tube_submersion {E N B : Type*}
    [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
    [NormedAddCommGroup N] [InnerProductSpace ℝ N] [FiniteDimensional ℝ N]
    [NormedAddCommGroup B] [NormedSpace ℝ B] [FiniteDimensional ℝ B]
    (f : E × N → B) (a : E) (hf : ContDiffAt ℝ ∞ f (a, 0))
    (surj : Function.Surjective (fderiv ℝ (fun x : E => f (x, 0)) a))
    (S : Set (E × N)) (T : E × N → Submodule ℝ (E × N))
    (off : ∀ z ∈ S, z.2 ≠ 0)
    (whitney : ∀ (x : ℕ → E × N), (∀ i, x i ∈ S) → Filter.Tendsto x Filter.atTop (𝓝 (a, 0)) →
      ∀ u : N, Filter.Tendsto (fun i => NormedSpace.normalize (x i).2) Filter.atTop (𝓝 u) →
      ∀ (v : E) (s : ℝ), ∃ w : ℕ → E × N, (∀ i, w i ∈ T (x i)) ∧
        Filter.Tendsto w Filter.atTop (𝓝 (v, s • u))) :
    ∃ r : E × N → E, ContDiffAt ℝ ∞ r (a, 0) ∧
      (∀ᶠ x in 𝓝 a, r (x, 0) = x) ∧ (∀ᶠ z in 𝓝 (a, (0 : N)), f (r z, 0) = f z) ∧
      ∀ᶠ z in 𝓝[S] (a, (0 : N)), Function.Surjective
        (fun v : T z => fderiv ℝ (fun y : E × N => (r y, ‖y.2‖ ^ 2)) z v.val)

end Lax428416.ControlTubes
end
