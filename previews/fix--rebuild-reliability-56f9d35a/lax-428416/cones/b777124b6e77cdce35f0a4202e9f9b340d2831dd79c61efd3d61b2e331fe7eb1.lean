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

axiom compact_relative_retraction {E N B : Type*}
    [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
    [NormedAddCommGroup N] [NormedSpace ℝ N] [FiniteDimensional ℝ N]
    [NormedAddCommGroup B] [InnerProductSpace ℝ B] [FiniteDimensional ℝ B]
    (K : Set E) (compact : IsCompact K) (f : E × N → B)
    (smooth : ∀ a ∈ K, ContDiffAt ℝ ∞ f (a, 0))
    (surj : ∀ a ∈ K, Function.Surjective (fderiv ℝ (fun x : E => f (x, 0)) a)) :
    ∃ r : E × N → E, ∀ a ∈ K, ContDiffAt ℝ ∞ r (a, 0) ∧
      (∀ᶠ x in 𝓝 a, r (x, 0) = x) ∧ (∀ᶠ z in 𝓝 (a, (0 : N)), f (r z, 0) = f z)

end Lax428416.ControlTubes
end
