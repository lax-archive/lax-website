-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.RCLike.Basic
import Mathlib.Geometry.Manifold.LocalDiffeomorph
import Mathlib.Topology.Maps.Proper.Basic
import Mathlib.Topology.Sets.Compacts

-- Lax142682.HypersurfaceResolution
section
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

/-- An open submanifold with its induced analytic structure. -/
noncomputable def Space.restrict (M : Space 𝕜 E) (U : Opens M) : Space 𝕜 E where
  carrier := U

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

/-- A finite sequence ending in a normal crossings cover of the zero set. Its
modified and terminal stages are analytic manifolds with the same model space. -/
inductive Resolves : (M : Space 𝕜 E) → (M → 𝕜) → Prop where
  | crossings {M : Space 𝕜 E} {f : M → 𝕜} {n : ℕ} (ψ : E ≃L[𝕜] (Fin n → 𝕜))
      {ι : Type} (D : ι → Set M) (snc : NormalCrossings ψ D)
      (covers : ∀ x, f x = 0 → ∃ j, x ∈ D j) : Resolves M f
  | modification {M N : Space 𝕜 E} {f : M → 𝕜} (π : N → M)
      (analytic : ContMDiff 𝓘(𝕜,E) 𝓘(𝕜,E) ω π) (proper : IsProperMap π)
      (onto : Function.Surjective π) (C : Set M) {n c : ℕ} (ψ : E ≃L[𝕜] (Fin n → 𝕜))
      (center : ClosedSubmanifold ψ C c) (positive : C.Nonempty → 0 < n ∧ 0 < c)
      (exceptional : ClosedSubmanifold ψ (π ⁻¹' C) 1)
      (regular : IsLocalDiffeomorphOn 𝓘(𝕜,E) 𝓘(𝕜,E) ω π (π ⁻¹' Cᶜ))
      (bijective : BijOn π (π ⁻¹' Cᶜ) Cᶜ)
      (next : Resolves N (f ∘ π)) : Resolves M f

/-- A finite resolution exists on a neighborhood of each compact set. -/
axiom exists_resolution [FiniteDimensional 𝕜 E] (M : Space 𝕜 E) (f : M → 𝕜)
    (analytic : ContMDiff 𝓘(𝕜,E) 𝓘(𝕜) ω f) (nonzero : ∀ x, ∃ᶠ y in 𝓝 x, f y ≠ 0)
    (K : Compacts M) : ∃ U : Opens M, (K : Set M) ⊆ U ∧ Resolves (M.restrict U) (f ∘ Subtype.val)

end Lax142682.HypersurfaceResolution
end
