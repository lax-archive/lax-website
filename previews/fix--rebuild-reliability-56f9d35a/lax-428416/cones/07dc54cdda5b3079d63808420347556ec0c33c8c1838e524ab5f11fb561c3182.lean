-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Category.ModuleCat.Abelian
import Mathlib.Algebra.Category.ModuleCat.Colimits
import Mathlib.Algebra.Homology.EulerCharacteristic
import Mathlib.AlgebraicTopology.SingularHomology.Basic
import Mathlib.Analysis.Analytic.Order
import Mathlib.Analysis.Calculus.ContDiff.Comp
import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.Calculus.FDeriv.Pow
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.InnerProductSpace.Projection.FiniteDimensional
import Mathlib.Analysis.Normed.Module.Normalize
import Mathlib.MeasureTheory.Function.Jacobian
import Mathlib.MeasureTheory.Measure.Haar.InnerProductSpace
import Mathlib.Topology.FiberBundle.IsHomeomorphicTrivialBundle
import Mathlib.Topology.Homotopy.Equiv
import Mathlib.Topology.MetricSpace.HausdorffDistance

-- Lax428416.Trajectory
section
namespace Lax428416.Trajectory
end Lax428416.Trajectory
end

-- Lax428416.AnalyticStratification
section
namespace Lax428416.AnalyticStratification

open Filter

open scoped Topology

open Trajectory Set

/-- Frontier incidence of a lower piece with a fixed upper piece. -/
def FrontierPair {X : Type*} [TopologicalSpace X] (A W : Set X) : Prop :=
  W ⊆ closure A ∨ Disjoint W (closure A)

/-- Analytic supports, smooth open parts, and the exceptional supports of a
pairwise regularity condition. Descending chains concern the chosen supports. -/
structure StratifyingConditions (X : Type*) [TopologicalSpace X] where
  support : Set X → Prop
  smooth : Set X → Prop
  regular : Set X → Set X → Prop
  descending : WellFounded (fun C D : {s : Set X // support s} => C.val ⊂ D.val)
  closed : ∀ {C}, support C → IsClosed C
  union_mem : ∀ {C D}, support C → support D → support (C ∪ D)
  inter_mem : ∀ {C D}, support C → support D → support (C ∩ D)
  smooth_part : ∀ C, support C → C.Nonempty →
    ∃ W ⊆ C, W.Nonempty ∧ smooth W ∧ support (C \ W)
  smooth_cut : ∀ {W Z}, smooth W → support Z → (W \ Z).Nonempty → smooth (W \ Z)
  regular_cut : ∀ {A W Z}, regular A W → support Z → regular A (W \ Z)
  generic_pair : ∀ {A W}, smooth A → smooth W → Disjoint A W → W.Nonempty →
    ∃ Z, support Z ∧ (W \ Z).Nonempty ∧ regular A (W \ Z) ∧ FrontierPair A (W \ Z)

axiom finite_stratification {X : Type*} [TopologicalSpace X] (H : StratifyingConditions X)
    (C : Set X) (hC : H.support C) :
    ∃ L : List (Set X), (∀ x, x ∈ C ↔ ∃ W ∈ L, x ∈ W) ∧
      (∀ W ∈ L, W.Nonempty ∧ H.smooth W ∧ IsLocallyClosed W) ∧
      L.Pairwise (fun A W => Disjoint A (closure W) ∧ H.regular A W ∧ FrontierPair A W)

end Lax428416.AnalyticStratification
end
