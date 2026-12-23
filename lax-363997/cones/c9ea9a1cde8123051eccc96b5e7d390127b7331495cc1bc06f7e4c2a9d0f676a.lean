-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Convex.Independent
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.LinearAlgebra.AffineSpace.FiniteDimensional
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

/-- The diameter of a point set: the largest distance between two of its points. -/
noncomputable def diam (Q : Finset Plane) : ℝ :=
  Metric.diam (Q : Set Plane)

/-- The smallest distance between two different points of a point set. -/
noncomputable def minDist (Q : Finset Plane) : ℝ :=
  Set.infsep (Q : Set Plane)

/-- The spread of a point set. -/
noncomputable def spread (Q : Finset Plane) : ℝ :=
  diam Q / minDist Q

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

-- Lax363997.AddedPoints
section
namespace Lax363997.AddedPoints

open Lax363997.PointSets Lax363997.HereditaryPatterns Real

/-- If `P ∩ K` is the disjoint union of `Q` and `Z`, where `K` is convex, `|Q| ≥ 4 g` and `|Z| ≤ |Q| / (2 g)`,
then `|𝓛(P)| ≥ h |Q|³ / (1024 π² g⁴ Δ²)`, where `Δ` is the spread of `Q`. -/
axiom card_ge (𝓛 : HereditaryPattern) {g h : ℕ} (h𝓛 : 𝓛.IsOfType g h)
    {P Q Z : Finset Plane} (hP : GeneralPosition P) {K : Set Plane} (hK : Convex ℝ K)
    (hPK : (P : Set Plane) ∩ K = (Q : Set Plane) ∪ (Z : Set Plane)) (hQZ : Disjoint Q Z)
    (hQ : 4 * g ≤ Q.card) (hZ : (Z.card : ℝ) ≤ Q.card / (2 * g)) :
    h * (Q.card : ℝ) ^ 3 / (1024 * π ^ 2 * g ^ 4 * spread Q ^ 2) ≤ (𝓛.family P).card

end Lax363997.AddedPoints
end
