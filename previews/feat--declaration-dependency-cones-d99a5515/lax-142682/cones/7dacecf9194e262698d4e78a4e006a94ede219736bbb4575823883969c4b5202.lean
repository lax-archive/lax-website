-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.RCLike.Basic
import Mathlib.Geometry.Manifold.LocalDiffeomorph
import Mathlib.Topology.Maps.Proper.Basic
import Mathlib.Topology.Sets.Compacts

-- Lax142682.HypersurfaceResolution
section
namespace Lax142682.HypersurfaceResolution.ClosedSubmanifold
end Lax142682.HypersurfaceResolution.ClosedSubmanifold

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

/-- An open submanifold with its induced analytic structure. -/
noncomputable def Space.restrict (M : Space 𝕜 E) (U : Opens M) : Space 𝕜 E where
  carrier := U

end Lax142682.HypersurfaceResolution
end
