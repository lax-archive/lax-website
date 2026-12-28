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

axiom relative_tube {E N B : Type*}
    [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
    [NormedAddCommGroup N] [NormedSpace ℝ N] [FiniteDimensional ℝ N]
    [NormedAddCommGroup B] [NormedSpace ℝ B] [FiniteDimensional ℝ B]
    (f : E × N → B) (a : E) (hf : ContDiffAt ℝ ∞ f (a, 0))
    (surj : Function.Surjective (fderiv ℝ (fun x : E => f (x, 0)) a)) :
    ∃ e : OpenPartialHomeomorph (E × N) (E × N),
      (a, 0) ∈ e.source ∧ e (a, 0) = (a, 0) ∧
      ContDiffAt ℝ ∞ (fun z => e z) (a, 0) ∧ ContDiffAt ℝ ∞ (fun z => e.symm z) (a, 0) ∧
      ∀ᶠ z in 𝓝 (a, (0 : N)),
        (e z).2 = z.2 ∧ f ((e z).1, 0) = f z ∧ (z.2 = 0 → e z = z)

end Lax428416.ControlTubes
end
