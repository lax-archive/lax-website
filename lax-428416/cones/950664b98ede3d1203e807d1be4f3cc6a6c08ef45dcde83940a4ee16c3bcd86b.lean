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

axiom compact_implicit_correction {B Z : Type*}
    [NormedAddCommGroup B] [NormedSpace ℝ B] [FiniteDimensional ℝ B]
    [NormedAddCommGroup Z] [NormedSpace ℝ Z] [FiniteDimensional ℝ Z]
    (K : Set Z) (compact : IsCompact K) (G : B × Z → B)
    (smooth : ∀ a ∈ K, ContDiffAt ℝ ∞ G (0, a)) (zero : ∀ a ∈ K, G (0, a) = 0)
    (regular : ∀ a ∈ K, Function.Bijective (fderiv ℝ (fun b : B => G (b, a)) 0)) :
    ∃ (d : Z → B) (U : Set (B × Z)), IsOpen U ∧
      (∀ a ∈ K, (0, a) ∈ U ∧ d a = 0 ∧ ContDiffAt ℝ ∞ d a ∧
        ∀ᶠ z in 𝓝 a, (d z, z) ∈ U ∧ G (d z, z) = 0) ∧
      ∀ p ∈ U, G p = 0 → p.1 = d p.2

end Lax428416.ControlTubes
end
