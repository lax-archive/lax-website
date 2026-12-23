-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Convex.Independent
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.LinearAlgebra.AffineSpace.FiniteDimensional
import Mathlib.MeasureTheory.Constructions.Pi
import Mathlib.MeasureTheory.Measure.Haar.InnerProductSpace
import Mathlib.Topology.MetricSpace.Infsep

-- Lax363997.PointSets
section
namespace Lax363997.PointSets

/-- The Euclidean plane. -/
abbrev Plane : Type := EuclideanSpace ℝ (Fin 2)

/-- `P` is in general position: no three points of `P` lie on a line. -/
def GeneralPosition (P : Finset Plane) : Prop :=
  ∀ a ∈ P, ∀ b ∈ P, ∀ c ∈ P, a ≠ b → a ≠ c → b ≠ c →
    ¬ Collinear ℝ ({a, b, c} : Set Plane)

end Lax363997.PointSets
end

-- Lax363997.HereditaryPatterns
section
namespace Lax363997.HereditaryPatterns

open Lax363997.PointSets

/-- A hereditary pattern. -/
structure HereditaryPattern where
  /-- The family `𝓛(Q)`. -/
  family : Finset Plane → Finset (Finset Plane)
  /-- The members of `𝓛(Q)` are subsets of `Q`. -/
  subset_of_mem : ∀ Q, GeneralPosition Q → ∀ L ∈ family Q, L ⊆ Q
  /-- Every member has at least two elements. -/
  two_le_card : ∀ Q, GeneralPosition Q → ∀ L ∈ family Q, 2 ≤ L.card
  /-- If `K` is convex and `P' = P ∩ K`, then `𝓛(P') ⊆ 𝓛(P)`. -/
  hereditary : ∀ P, GeneralPosition P → ∀ K : Set Plane, Convex ℝ K →
    ∀ P' : Finset Plane, (P' : Set Plane) = (P : Set Plane) ∩ K → family P' ⊆ family P

/-- The pattern `𝓛` is of type `(g, h)`: every set of `g` points has at least `h` members. -/
def HereditaryPattern.IsOfType (𝓛 : HereditaryPattern) (g h : ℕ) : Prop :=
  2 ≤ g ∧ 1 ≤ h ∧ ∀ Q, GeneralPosition Q → Q.card = g → h ≤ (𝓛.family Q).card

end Lax363997.HereditaryPatterns
end

-- Lax363997.RandomPoints
section
namespace Lax363997.RandomPoints

open Lax363997.PointSets Lax363997.HereditaryPatterns MeasureTheory

open Classical in
/-- The expected number of members of `𝓛(P)` is at least `κ n²` if `P` is the set of `n` independent
`μ`-random points `x 0, …, x (n - 1)` and `n` is large. -/
axiom expectation_ge (μ : Measure Plane) [IsProbabilityMeasure μ] (hμ : μ ≪ volume) {g : ℕ}
    (hg : 2 ≤ g) :
    ∃ κ : ℝ, 0 < κ ∧ ∃ n₀ : ℕ, ∀ n ≥ n₀, ∀ (h : ℕ) (𝓛 : (Fin n → Plane) → HereditaryPattern),
      (∀ x, (𝓛 x).IsOfType g h) →
        ENNReal.ofReal (κ * (n : ℝ) ^ 2) ≤
          ∫⁻ x, (((𝓛 x).family (Finset.univ.image x)).card : ENNReal)
            ∂(Measure.pi fun _ : Fin n => μ)

end Lax363997.RandomPoints
end
