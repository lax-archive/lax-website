-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.RCLike.Basic
import Mathlib.Geometry.Manifold.LocalDiffeomorph
import Mathlib.Topology.Maps.Proper.Basic
import Mathlib.Topology.Sets.Compacts

-- Lax142682.HypersurfaceResolution
section
namespace Lax142682.HypersurfaceResolution.Resolves
end Lax142682.HypersurfaceResolution.Resolves

open Filter Set TopologicalSpace

open scoped Topology Manifold ContDiff

namespace Lax142682.HypersurfaceResolution

variable {𝕜 : Type} [RCLike 𝕜] {E : Type} [NormedAddCommGroup E] [NormedSpace 𝕜 E]

/-- A second-countable Hausdorff analytic manifold with a fixed model space. -/
structure Space (𝕜 E : Type) [RCLike 𝕜] [NormedAddCommGroup E] [NormedSpace 𝕜 E] where
  carrier : Type
  [top : TopologicalSpace carrier]
  [charted : ChartedSpace E carrier]
  [manifold : IsManifold 𝓘(𝕜,E) ω carrier]
  [hausdorff : T2Space carrier]
  [secondCountable : SecondCountableTopology carrier]

attribute [instance] Space.top Space.charted Space.manifold Space.hausdorff Space.secondCountable

/-- A closed analytic submanifold of codimension `c` is locally cut out by
`c` distinct coordinates of an analytic chart. -/
structure ClosedSubmanifold {M : Type} [TopologicalSpace M] [ChartedSpace E M] {n : ℕ}
    (ψ : E ≃L[𝕜] (Fin n → 𝕜)) (S : Set M) (c : ℕ) : Prop where
  isClosed : IsClosed S
  adapted : ∀ a ∈ S, ∃ (φ : OpenPartialHomeomorph M E) (σ : Fin c ↪ Fin n),
    a ∈ φ.source ∧ φ ∈ IsManifold.maximalAtlas 𝓘(𝕜,E) ω M ∧
      ∀ x ∈ φ.source, x ∈ S ↔ ∀ i, ψ (φ x) (σ i) = 0

/-- A locally finite family of smooth hypersurfaces admitting simultaneous
coordinate equations with distinct coordinates for all members through a point. -/
structure NormalCrossings {M : Type} [TopologicalSpace M] [ChartedSpace E M]
    {n : ℕ} (ψ : E ≃L[𝕜] (Fin n → 𝕜)) {ι : Type} (D : ι → Set M) : Prop where
  smooth : ∀ i, ClosedSubmanifold ψ (D i) 1
  locallyFinite : LocallyFinite D
  adapted : ∀ a : M, ∃ (φ : OpenPartialHomeomorph M E) (σ : {j // a ∈ D j} ↪ Fin n),
    φ ∈ IsManifold.maximalAtlas 𝓘(𝕜,E) ω M ∧ a ∈ φ.source ∧
      ∀ j : {j // a ∈ D j}, ∀ x ∈ φ.source, x ∈ D j.val ↔ ψ (φ x) (σ j) = 0

end Lax142682.HypersurfaceResolution
end
