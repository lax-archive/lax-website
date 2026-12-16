-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Calculus.ContDiff.Operations
import Mathlib.Analysis.Calculus.Implicit
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.Normed.Module.FiniteDimension
import Mathlib.Dynamics.Flow
import Mathlib.Topology.Maps.Proper.Basic

-- Lax428416.CoordinateFlows
section
namespace Lax428416.CoordinateFlows

open Set Metric

open scoped ContDiff Topology

axiom continuous_endpoint_of_control {I J X Y : Type*} [TopologicalSpace I] [CompactSpace I] [PreconnectedSpace I]
    [TopologicalSpace J] [TopologicalSpace X] [T2Space X] [TopologicalSpace Y] [T2Space Y]
    (U : Set X) (c : U → Y) (proper : IsProperMap c) (path : J → I → X) (control : J → I → Y)
    (cp : ∀ j, Continuous (path j)) (cc : ∀ j, Continuous (control j))
    (j₀ : J) (a b : I) (initial : ∀ᶠ j in 𝓝 j₀, ∃ z : U, z.val = path j a ∧ c z = control j a)
    (local_eq : ∀ j t, (∃ z : U, z.val = path j t ∧ c z = control j t) →
      ∀ᶠ s in 𝓝 t, ∃ z : U, z.val = path j s ∧ c z = control j s)
    (separates : ∀ z : U, c z = control j₀ b → z.val = path j₀ b)
    (limit : ContinuousAt (fun j => control j b) j₀) : ContinuousAt (fun j => path j b) j₀

end Lax428416.CoordinateFlows
end
