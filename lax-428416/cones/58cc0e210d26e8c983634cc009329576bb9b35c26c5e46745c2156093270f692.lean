-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Normed.Module.Basic
import Mathlib.Topology.Homotopy.Equiv
import Mathlib.Topology.Maps.Proper.Basic
import Mathlib.Topology.Piecewise

-- Lax428416.ModificationDescent
section
namespace Lax428416.ModificationDescent

open Set ContinuousMap

open scoped unitInterval

structure DeformsOnto {X : Type*} [TopologicalSpace X] (S : Set X) where
  H : C(I × X, X)
  start : ∀ x, H (0, x) = x
  stop : ∀ x, H (1, x) ∈ S
  fixes : ∀ t, ∀ x ∈ S, H (t, x) = x

axiom closed_union_deformation {X : Type*} [TopologicalSpace X] (K Z : Set X)
    (closedK : IsClosed K) (closedZ : IsClosed Z) (D : DeformsOnto {z : Z | z.val ∈ K}) :
    Nonempty (DeformsOnto {x : (K ∪ Z : Set X) | x.val ∈ K})

end Lax428416.ModificationDescent
end
