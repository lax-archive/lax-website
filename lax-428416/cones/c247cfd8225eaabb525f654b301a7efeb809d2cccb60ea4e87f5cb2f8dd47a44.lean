-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Category.ModuleCat.Abelian
import Mathlib.Algebra.Category.ModuleCat.Colimits
import Mathlib.Algebra.Homology.EulerCharacteristic
import Mathlib.AlgebraicTopology.SingularHomology.Basic
import Mathlib.Analysis.Analytic.Order
import Mathlib.Analysis.Calculus.ContDiff.Operations
import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.Calculus.Implicit
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.Normed.Module.Basic
import Mathlib.Analysis.Normed.Module.FiniteDimension
import Mathlib.Dynamics.Flow
import Mathlib.Topology.FiberBundle.IsHomeomorphicTrivialBundle
import Mathlib.Topology.Homotopy.Equiv
import Mathlib.Topology.Maps.Proper.Basic
import Mathlib.Topology.MetricSpace.HausdorffDistance
import Mathlib.Topology.Piecewise

-- Lax428416.CoordinateFlows
section
namespace Lax428416.CoordinateFlows

open Set Metric

open scoped ContDiff Topology

abbrev Coordinates (m : ℕ) := Fin m → ℝ

end Lax428416.CoordinateFlows
end

-- Lax428416.Trajectory
section
namespace Lax428416.Trajectory
end Lax428416.Trajectory
end

-- Lax428416.MilnorFiber
section
namespace Lax428416.MilnorFiber
end Lax428416.MilnorFiber
end

-- Lax428416.MilnorTube
section
namespace Lax428416.MilnorTube
end Lax428416.MilnorTube
end

-- Lax428416.ModificationDescent
section
namespace Lax428416.ModificationDescent

open Set ContinuousMap

open scoped unitInterval

def InclusionEquivalence {X : Type*} [TopologicalSpace X] (S : Set X) : Prop :=
  ∃ e : HomotopyEquiv S X, ∀ x : S, e x = x.val

/-- The homotopy extension property for the inclusion of the subspace. -/
structure RelativeExtension {X : Type} [TopologicalSpace X] (S : Set X) : Prop where
  extend : ∀ (T : Type) [TopologicalSpace T] (f : C(X,T)) (h : C(I × S,T)),
    (∀ a : S, h (0,a) = f a.val) → ∃ k : C(I × X,T),
      (∀ x, k (0,x) = f x) ∧ ∀ t (a : S), k (t,a.val) = h (t,a)

end Lax428416.ModificationDescent
end

-- Lax428416.FiberDescent
section
namespace Lax428416.FiberDescent

open Set Trajectory MilnorFiber MilnorTube ModificationDescent CoordinateFlows

/-- A finite diagram of modifications of a pair. Leaves are product charts
in which the given subset is a fiber. At each modification only the
upstairs union needs a separate homotopy extension proof. -/
inductive ResolutionOfInclusion : (X : Type) → [TopologicalSpace X] → Set X → Prop where
  | product {X M : Type} [TopologicalSpace X] [TopologicalSpace M] {K : Set X} {d : ℕ}
      (e : X ≃ₜ Coordinates d × M) (b : Coordinates d) (slice : ∀ x, x ∈ K ↔ (e x).1 = b) :
      ResolutionOfInclusion X K
  | modification {X Y : Type} [TopologicalSpace X] [TopologicalSpace Y] {K : Set X}
      (p : Y → X) (proper : IsProperMap p) (onto : Function.Surjective p) (Z : Set X)
      (closedZ : IsClosed Z) (closedK : IsClosed K)
      (outside : ∀ y y', p y ∉ Z → p y = p y' → y = y')
      (upstairs : ResolutionOfInclusion Y (p ⁻¹' K))
      (center : ResolutionOfInclusion Z {z | z.val ∈ K})
      (exceptional : ResolutionOfInclusion (p ⁻¹' Z) {y | p y.val ∈ K})
      (extUnion : RelativeExtension (p ⁻¹' (K ∪ Z))) : ResolutionOfInclusion X K

axiom inclusion_of_resolution {X : Type} [TopologicalSpace X] (K : Set X)
    (resolved : ResolutionOfInclusion X K) : InclusionEquivalence K

end Lax428416.FiberDescent
end
