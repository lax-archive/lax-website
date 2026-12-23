-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Convex.Independent
import Mathlib.Analysis.InnerProductSpace.PiL2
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

/-- A set of `n` points is `α`-dense if its spread is at most `α √n`. -/
def IsDense (α : ℝ) (P : Finset Plane) : Prop :=
  spread P ≤ α * √P.card

end Lax363997.PointSets
end

-- Lax363997.MonochromaticPolygons
section
namespace Lax363997.MonochromaticPolygons

open Lax363997.PointSets

open Classical in
/-- The number of sets `T` of `r` points of `P` of the same colour which are the vertex set of a polygon with at
most `s` points of `P` in its interior. Here `R T A` means that `A` is the interior of a polygon with vertex
set `T`. -/
noncomputable def numPolygons {C : Type*} (R : Finset Plane → Set Plane → Prop) (χ : Plane → C)
    (r s : ℕ) (P : Finset Plane) : ℕ :=
  (P.powerset.filter fun T : Finset Plane => T.card = r ∧ (∀ x ∈ T, ∀ y ∈ T, χ x = χ y) ∧
    ∃ A, R T A ∧ (P.filter fun p => p ∈ A).card ≤ s).card

/-- If every large point set with `c` colours determines a monochromatic `r`-gon with at most `s` interior
points, then large `α`-dense sets of `n` points with `c` colours determine at least `ε n²` of them. -/
axiom many_polygons {c r s : ℕ} (hr : 3 ≤ r) (R : Finset Plane → Set Plane → Prop)
    (hR : ∀ T A, R T A → A ⊆ convexHull ℝ (T : Set Plane))
    (hex : ∃ g, ∀ (χ : Plane → Fin c) (Q : Finset Plane), GeneralPosition Q → g ≤ Q.card →
      0 < numPolygons R χ r s Q) (α : ℝ) :
    ∃ ε : ℝ, 0 < ε ∧ ∃ n₀ : ℕ, ∀ (χ : Plane → Fin c) (P : Finset Plane), GeneralPosition P →
      n₀ ≤ P.card → IsDense α P → ε * (P.card : ℝ) ^ 2 ≤ numPolygons R χ r s P

end Lax363997.MonochromaticPolygons
end
