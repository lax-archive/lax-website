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

open Filter

open scoped Topology

abbrev Point (𝕜 : Type*) [RCLike 𝕜] (n : ℕ) := EuclideanSpace 𝕜 (Fin n)

variable {𝕜 : Type*} [RCLike 𝕜] {n : ℕ}

end Lax428416.Trajectory
end

-- Lax428416.MilnorFiber
section
namespace Lax428416.MilnorFiber

open Trajectory Filter

open scoped Topology

variable {n k : ℕ}

abbrev Family (n k : ℕ) := Point ℂ n × ℂ → Fin k → ℂ

def nearby (p : ℝ → ℂ → Prop) : Prop :=
  ∀ᶠ δ : ℝ in 𝓝[>] 0, ∀ᶠ ε : ℂ in 𝓝[≠] 0, p δ ε

def fiber (F : Family n k) (δ : ℝ) (ε : ℂ) : Set (Point ℂ n) :=
  {x | x ∈ Metric.ball 0 δ ∧ F (x, ε) = 0}

end Lax428416.MilnorFiber
end

-- Lax428416.MilnorTube
section
namespace Lax428416.MilnorTube

open Trajectory MilnorFiber Set Metric Filter

open scoped Topology

abbrev Base := ℝ × ℂ

def Total {n k : ℕ} (F : Family n k) (U : Set Base) :=
  {z : U × Point ℂ n // z.2 ∈ fiber F z.1.val.1 z.1.val.2}

instance {n k : ℕ} {F : Family n k} {U : Set Base} : TopologicalSpace (Total F U) :=
  inferInstanceAs (TopologicalSpace (Subtype _))

def projection {n k : ℕ} (F : Family n k) (U : Set Base) (z : Total F U) : U := z.val.1

def puncturedDisk (η : ℝ) : Set ℂ := ball 0 η \ {0}

end Lax428416.MilnorTube
end

-- Lax428416.ModificationDescent
section
namespace Lax428416.ModificationDescent

open Set ContinuousMap

open scoped unitInterval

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

/-- The parameter fiber as a closed slice of the total open-ball family on U. -/
def slice {n k : ℕ} (F : Family n k) (U : Set Base) (q : U) : Set (Total F U) := {w | projection F U w = q}

axiom stable_of_local_modifications {n k : ℕ} (F : Family n k)
    (bands : ∃ R : ℝ, 0 < R ∧ ∀ r ∈ Set.Ioo 0 R, ∃ l u η : ℝ, r ∈ Ioo l u ∧ 0 < η ∧
      ∀ p ∈ Ioo l u ×ˢ puncturedDisk η, ∃ U : Set Base, IsOpen U ∧ p ∈ U ∧
        ∀ q : U, ResolutionOfInclusion (Total F U) (slice F U q)) :
    ∃ (δ₀ : ℝ) (ε₀ : ℂ), 0 < δ₀ ∧ ε₀ ≠ 0 ∧ nearby fun δ ε =>
      Nonempty (ContinuousMap.HomotopyEquiv (fiber F δ ε) (fiber F δ₀ ε₀))

end Lax428416.FiberDescent
end
