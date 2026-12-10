-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.RCLike.Basic
import Mathlib.Geometry.Manifold.LocalDiffeomorph
import Mathlib.LinearAlgebra.FiniteDimensional.Defs

-- Lax142682.Monomialization
section
namespace Lax142682.Monomialization

open Set Filter Topology

open scoped Manifold ContDiff

axiom simultaneous_monomialization_on_manifold {𝕜 : Type} [RCLike 𝕜] {n k : ℕ}
    {E : Type} [NormedAddCommGroup E] [NormedSpace 𝕜 E] [FiniteDimensional 𝕜 E]
    (ψ : E ≃L[𝕜] (Fin n → 𝕜)) {X : Type} [TopologicalSpace X] [ChartedSpace E X]
    [IsManifold 𝓘(𝕜, E) ω X] [T2Space X] [SecondCountableTopology X]
    (f : Fin k → X → 𝕜) (hf : ∀ i, ContMDiff 𝓘(𝕜, E) 𝓘(𝕜) ω (f i))
    (nz : ∀ x, ∃ᶠ y in 𝓝 x, (∏ i, f i y) ≠ 0) :
    ∃ (Y : Type) (_ : TopologicalSpace Y) (_ : ChartedSpace E Y),
      T2Space Y ∧ SecondCountableTopology Y ∧ IsManifold 𝓘(𝕜, E) ω Y ∧
      ∃ (π : Y → X), IsProperMap π ∧ Function.Surjective π ∧ ContMDiff 𝓘(𝕜, E) 𝓘(𝕜, E) ω π ∧
      IsLocalDiffeomorphOn 𝓘(𝕜, E) 𝓘(𝕜, E) ω π (π ⁻¹' {x | (∏ i, f i x) ≠ 0}) ∧
      Set.BijOn π (π ⁻¹' {x | (∏ i, f i x) ≠ 0}) {x | (∏ i, f i x) ≠ 0} ∧
      ∀ q : Y, ∃ c : OpenPartialHomeomorph Y E,
        c ∈ IsManifold.maximalAtlas 𝓘(𝕜, E) ω Y ∧ q ∈ c.source ∧
        ∀ i, ∃ (e : Fin n → ℕ) (u : E → 𝕜),
          AnalyticAt 𝕜 u (c q) ∧ u (c q) ≠ 0 ∧
            ∀ᶠ z in 𝓝 (c q), f i (π (c.symm z)) = u z * ∏ j, (ψ z j) ^ e j

end Lax142682.Monomialization
end
