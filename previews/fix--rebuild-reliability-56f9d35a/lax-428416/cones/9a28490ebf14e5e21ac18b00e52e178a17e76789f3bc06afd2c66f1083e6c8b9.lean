-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Calculus.ContDiff.Operations
import Mathlib.Analysis.Calculus.Implicit
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.Normed.Module.FiniteDimension
import Mathlib.Analysis.ODE.ExistUnique
import Mathlib.Dynamics.Flow
import Mathlib.Topology.LocallyClosed
import Mathlib.Topology.Maps.Proper.Basic

-- Lax428416.CoordinateFlows
section
namespace Lax428416.CoordinateFlows

open Set Metric

open scoped ContDiff Topology

abbrev Coordinates (m : ℕ) := Fin m → ℝ

end Lax428416.CoordinateFlows
end

-- Lax428416.NormalCrossingFlows
section
namespace Lax428416.NormalCrossingFlows

open Set Filter Lax428416.CoordinateFlows

open scoped Topology ContDiff

/-- A coordinate subspace. A block of two real coordinates models one complex divisor. -/
def face {d : ℕ} (B : Finset (Fin d)) : Set (Coordinates d) := {x | ∀ j ∈ B, x j = 0}

/-- Submersivity on the smallest incident coordinate intersection. -/
def FaceSubmersion {d m k : ℕ} (D : Fin k → Finset (Fin d)) (p : Coordinates d → Coordinates m)
    (x : Coordinates d) : Prop :=
  ∀ c : Coordinates m, ∃ v : Coordinates d, (∀ i, x ∈ face (D i) → v ∈ face (D i)) ∧
    fderiv ℝ p x v = c

/-- Every differentiable map locally constant on the subset annihilates this vector. -/
def Tangent {d : ℕ} (S : Set (Coordinates d)) (x v : Coordinates d) : Prop :=
  ∀ h : Coordinates d → Coordinates d, DifferentiableAt ℝ h x →
    (∀ᶠ y in 𝓝[S] x, h y = h x) → fderiv ℝ h x v = 0

/-- In a crossing chart the incident boundary components are coordinate
subspaces and the base differential is onto on their smallest intersection. -/
def AdaptedSubmersionAt {d m k : ℕ} (S : Set (Coordinates d)) (B : Fin k → Set (Coordinates d))
    (p : Coordinates d → Coordinates m) (x : Coordinates d) : Prop :=
  ∃ (n : ℕ) (φ : Coordinates n → Coordinates d) (ψ : Coordinates d → Coordinates n)
    (D : Fin k → Finset (Fin n)), φ (ψ x) = x ∧
      (∀ᶠ y in 𝓝[S] x, φ (ψ y) = y) ∧ (∀ᶠ y in 𝓝 x, ContDiffAt ℝ ∞ ψ y) ∧
      ∀ᶠ u in 𝓝 (ψ x), ContDiffAt ℝ ∞ φ u ∧ φ u ∈ S ∧
        (∀ i, φ u ∈ B i ↔ x ∈ B i ∧ u ∈ face (D i)) ∧ FaceSubmersion D (p ∘ φ) u ∧ ψ (φ u) = u

axiom embedded_horizontal_field {d m k : ℕ} (S : Set (Coordinates d)) (B : Fin k → Set (Coordinates d))
    (closed : IsLocallyClosed S) (p : Coordinates d → Coordinates m)
    (smooth : ∀ x ∈ S, ContDiffAt ℝ ∞ p x) (charts : ∀ x ∈ S, AdaptedSubmersionAt S B p x)
    (c : Coordinates m) : ∃ V : Coordinates d → Coordinates d, ∀ x ∈ S,
      ContDiffAt ℝ ∞ V x ∧ fderiv ℝ p x (V x) = c ∧ Tangent S x (V x) ∧
        ∀ i, x ∈ B i → Tangent (B i) x (V x)

end Lax428416.NormalCrossingFlows
end
