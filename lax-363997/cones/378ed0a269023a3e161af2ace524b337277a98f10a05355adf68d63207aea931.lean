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

/-- The diameter of a point set: the largest distance between two of its points. -/
noncomputable def diam (Q : Finset Plane) : ℝ :=
  Metric.diam (Q : Set Plane)

end Lax363997.PointSets
end

-- Lax363997.Strips
section
namespace Lax363997.Strips

open Lax363997.PointSets

/-- The closed strip of all points `x` with `a ≤ ⟨x, u⟩ ≤ b`. If `u` is a unit vector and `a ≤ b`,
then `b - a` is its width. -/
def strip (u : Plane) (a b : ℝ) : Set Plane :=
  {x | a ≤ inner ℝ x u ∧ inner ℝ x u ≤ b}

open Classical in
/-- There are `s ≥ ⌊n / g⌋ - |Z|` disjoint strips orthogonal to `u` which contain exactly `g` points of
`P` and no point of `Z`, and the sum of their widths is at most the diameter of `P \ Z`. -/
axiom exists_strips {P Z : Finset Plane} (hZP : Z ⊆ P) {g : ℕ} (hg : 2 ≤ g) {u : Plane}
    (hu : ‖u‖ = 1) (hinj : Set.InjOn (fun p : Plane => inner ℝ p u) P) :
    ∃ (s : ℕ) (a b : Fin s → ℝ),
      P.card / g ≤ s + Z.card ∧
      (∀ i, a i ≤ b i) ∧
      (∀ i j, i ≠ j → Disjoint (strip u (a i) (b i)) (strip u (a j) (b j))) ∧
      (∀ i, (P.filter (· ∈ strip u (a i) (b i))).card = g) ∧
      (∀ i, ∀ z ∈ Z, z ∉ strip u (a i) (b i)) ∧
      ∑ i, (b i - a i) ≤ diam (P \ Z)

end Lax363997.Strips
end
