-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.RCLike.Basic
import Mathlib.Geometry.Manifold.LocalDiffeomorph
import Mathlib.Topology.Maps.Proper.Basic
import Mathlib.Topology.Sets.Compacts

-- Lax142682.HypersurfaceResolution
section
namespace Lax142682.HypersurfaceResolution.NormalCrossings
end Lax142682.HypersurfaceResolution.NormalCrossings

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

instance : CoeSort (Space 𝕜 E) Type := ⟨Space.carrier⟩

/-- A closed analytic submanifold of codimension `c` is locally cut out by
`c` distinct coordinates of an analytic chart. -/
structure ClosedSubmanifold {M : Type} [TopologicalSpace M] [ChartedSpace E M] {n : ℕ}
    (ψ : E ≃L[𝕜] (Fin n → 𝕜)) (S : Set M) (c : ℕ) : Prop where
  isClosed : IsClosed S
  adapted : ∀ a ∈ S, ∃ (φ : OpenPartialHomeomorph M E) (σ : Fin c ↪ Fin n),
    a ∈ φ.source ∧ φ ∈ IsManifold.maximalAtlas 𝓘(𝕜,E) ω M ∧
      ∀ x ∈ φ.source, x ∈ S ↔ ∀ i, ψ (φ x) (σ i) = 0

/-- The subspace topology of a closed analytic submanifold carries the analytic
charts of the complementary coordinate space, with analytic inclusion. -/
axiom induced_structure {M : Space 𝕜 E} {n c : ℕ} (ψ : E ≃L[𝕜] (Fin n → 𝕜))
    (S : Set M) (hS : ClosedSubmanifold ψ S c) :
    ∃ _ : ChartedSpace (Fin (n - c) → 𝕜) S,
      IsManifold 𝓘(𝕜, Fin (n - c) → 𝕜) ω S ∧
      ContMDiff 𝓘(𝕜, Fin (n - c) → 𝕜) 𝓘(𝕜,E) ω (Subtype.val : S → M)

end Lax142682.HypersurfaceResolution
end
