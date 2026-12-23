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

-- Lax363997.FewMembers
section
namespace Lax363997.FewMembers

open Lax363997.PointSets Lax363997.HereditaryPatterns Real

/-- There is a subfamily `S` of `𝓛(P)` which consists of at least `m / 2` pairwise disjoint sets of
diameter at most `2 π |𝓛(P)| diam P / m²`, where `m = ⌊|P| / g⌋`. -/
axiom exists_small_members (𝓛 : HereditaryPattern) {g : ℕ} (h𝓛 : 𝓛.IsOfType g 1)
    {P : Finset Plane} (hP : GeneralPosition P) (hgP : g ≤ P.card) :
    ∃ S ⊆ 𝓛.family P, (S : Set (Finset Plane)).PairwiseDisjoint id ∧
      ((P.card / g : ℕ) : ℝ) / 2 ≤ S.card ∧
      ∀ L ∈ S, diam L ≤ 2 * π * (𝓛.family P).card * diam P / ((P.card / g : ℕ) : ℝ) ^ 2

end Lax363997.FewMembers
end
