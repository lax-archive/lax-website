-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.Ring.Int
import Mathlib.Analysis.Convex.Independent
import Mathlib.Analysis.Convex.Topology
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.LinearAlgebra.AffineSpace.FiniteDimensional
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Ring
import Mathlib.Topology.Algebra.Order.Field
import Mathlib.Topology.Order.OrderClosed

-- Lax219221.PointSets
section
namespace Lax219221.PointSets

/-- The Euclidean plane. -/
abbrev Plane : Type := EuclideanSpace ℝ (Fin 2)

/-- `H` is a `k`-hole of `P`: it consists of `k` points of `P` in convex position, and its convex
hull contains no other point of `P`. -/
def IsHole (k : ℕ) (P H : Finset Plane) : Prop :=
  H ⊆ P ∧ H.card = k ∧ ConvexIndependent ℝ (fun p : H => (p : Plane)) ∧
    ∀ p ∈ P, p ∈ convexHull ℝ (H : Set Plane) → p ∈ H

open Classical in
/-- The number `X_k(P)` of `k`-holes of `P`. -/
noncomputable def numHoles (k : ℕ) (P : Finset Plane) : ℕ :=
  (P.powerset.filter (IsHole k P)).card

end Lax219221.PointSets
end

-- Lax219221.LatticePolygons
section
namespace Lax219221.LatticePolygons
end Lax219221.LatticePolygons
end

-- Lax219221.Signatures
section
namespace Lax219221.Signatures

/-- A signature: signs `τ_l(i)` with `τ_l(i + 2^l) = -τ_l(i)`. -/
structure Signature where
  /-- The sign `τ_l(i)`. -/
  s : ℕ → ℤ → ℤ
  /-- The values are `1` and `-1`. -/
  sign : ∀ l i, s l i = 1 ∨ s l i = -1
  /-- The values at `i` and `i + 2^l` have different signs. -/
  anti : ∀ l i, s l (i + 2 ^ l) = -s l i

namespace Signature

variable (τ : Signature)

end Signature

/-- The three types of functions: `F_τ`, `F'_τ` (here `G`) and `H_τ`. -/
inductive Kind
  /-- The type `F`: the levels are merged in the pairs `(0,1), (2,3), …` -/
  | F
  /-- The type `F'`: level `0` is alone, and the pairs are `(1,2), (3,4), …` -/
  | G
  /-- The type `H`: no levels are merged. -/
  | H
  deriving DecidableEq

/-- The coefficient of `δ^n` in the function of the given type. -/
def coeff (τ : Signature) : Kind → ℕ → ℤ → ℤ
  | .F, n, i => 2 * τ.s (2 * n) i + τ.s (2 * n + 1) i
  | .G, 0, i => τ.s 0 i
  | .G, n + 1, i => 2 * τ.s (2 * n + 1) i + τ.s (2 * n + 2) i
  | .H, n, i => τ.s n i

/-- The function `F_τ`, `F'_τ` or `H_τ` with the parameter `δ`. -/
noncomputable def fn (K : Kind) (τ : Signature) (δ : ℝ) (i : ℤ) : ℝ :=
  ∑' n, δ ^ n * (coeff τ K n i : ℝ)

end Lax219221.Signatures
end

-- Lax219221.Position
section
namespace Lax219221.Position
end Lax219221.Position
end

-- Lax219221.PerturbedGrid
section
namespace Lax219221.PerturbedGrid

open Lax219221.PointSets Lax219221.Signatures Lax219221.Position Lax219221.LatticePolygons

open Filter Topology

/-- The grid with `K` columns and `L` rows. -/
noncomputable def grid (K L : ℕ) : Finset (ℤ × ℤ) :=
  Finset.Ico 0 (K : ℤ) ×ˢ Finset.Ico 0 (L : ℤ)

/-- The point to which the lattice point `A = (x, y)` is moved:
`(x + ε' F_τ'(y), y + ε F_τ(x))`. -/
noncomputable def pert (τ τ' : Signature) (δ ε ε' : ℝ) (A : ℤ × ℤ) : Plane :=
  !₂[(A.1 : ℝ) + ε' * fn .F τ' δ A.2, (A.2 : ℝ) + ε * fn .F τ δ A.1]

/-- The perturbed grid with `K` columns and `L` rows. -/
noncomputable def points (K L : ℕ) (τ τ' : Signature) (δ ε ε' : ℝ) : Finset Plane :=
  (grid K L).image (pert τ τ' δ ε ε')

/-- The condition `P δ ε ε'` holds if `δ > 0` is sufficiently small, `ε > 0` is sufficiently small
in terms of `δ`, and `ε' > 0` is sufficiently small in terms of `δ` and `ε`. -/
def ForSmall (P : ℝ → ℝ → ℝ → Prop) : Prop :=
  ∀ᶠ δ in 𝓝[>] (0 : ℝ), ∀ᶠ ε in 𝓝[>] (0 : ℝ), ∀ᶠ ε' in 𝓝[>] (0 : ℝ), P δ ε ε'

/-- (d) There are no holes with more than six vertices. -/
axiom no_large_holes (K L : ℕ) (τ τ' : Signature) : ForSmall fun δ ε ε' =>
  ∀ k, 7 ≤ k → numHoles k (points K L τ τ' δ ε ε') = 0

end Lax219221.PerturbedGrid
end
