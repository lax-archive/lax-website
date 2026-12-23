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

end Lax219221.PointSets
end

-- Lax219221.LatticePolygons
section
namespace Lax219221.LatticePolygons

open Lax219221.PointSets

/-- Twice the signed area of a triangle of lattice points. -/
def o (A B C : ℤ × ℤ) : ℤ := (B.1 - A.1) * (C.2 - A.2) - (B.2 - A.2) * (C.1 - A.1)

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

open Lax219221.Signatures

/-- `(j - i)` times the height of the point `(k, u k)` over the line through `(i, u i)` and
`(j, u j)`. -/
def D (u : ℤ → ℤ) (i k j : ℤ) : ℤ := u k * (j - i) - u i * (j - k) - u j * (k - i)

/-- The first non-zero term of the sequence is positive. -/
def LexPos (d : ℕ → ℤ) : Prop := ∃ n, (∀ m < n, d m = 0) ∧ 0 < d n

/-- `k` lies above the pair `i j`, for small `δ`. -/
def Above (K : Kind) (τ : Signature) (i k j : ℤ) : Prop :=
  LexPos fun n => D (coeff τ K n) i k j

/-- `k` lies below the pair `i j`, for small `δ`. -/
def Below (K : Kind) (τ : Signature) (i k j : ℤ) : Prop :=
  LexPos fun n => -D (coeff τ K n) i k j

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

/-- The condition `P δ ε ε'` holds if `δ > 0` is sufficiently small, `ε > 0` is sufficiently small
in terms of `δ`, and `ε' > 0` is sufficiently small in terms of `δ` and `ε`. -/
def ForSmall (P : ℝ → ℝ → ℝ → Prop) : Prop :=
  ∀ᶠ δ in 𝓝[>] (0 : ℝ), ∀ᶠ ε in 𝓝[>] (0 : ℝ), ∀ᶠ ε' in 𝓝[>] (0 : ℝ), P δ ε ε'

/-- Twice the signed area of the triangle `A B C`. It is positive if and only if `C` lies on the
left-hand side of the line from `A` to `B`. -/
def cr (A B C : Plane) : ℝ := (B 0 - A 0) * (C 1 - A 1) - (B 1 - A 1) * (C 0 - A 0)

/-- (c) Three points `A, B, C`, from left to right, on a non-vertical lattice line: `B` is moved
to the upper side of `A C` if and only if it lies above, with respect to `F_τ`. -/
axiom position (K L : ℕ) (τ τ' : Signature) : ForSmall fun δ ε ε' =>
  ∀ A ∈ grid K L, ∀ B ∈ grid K L, ∀ C ∈ grid K L, o A B C = 0 → A.1 < B.1 → B.1 < C.1 →
    (0 < cr (pert τ τ' δ ε ε' A) (pert τ τ' δ ε ε' C) (pert τ τ' δ ε ε' B) ↔
      Above .F τ A.1 B.1 C.1) ∧
    (0 < cr (pert τ τ' δ ε ε' A) (pert τ τ' δ ε ε' B) (pert τ τ' δ ε ε' C) ↔
      Below .F τ A.1 B.1 C.1)

end Lax219221.PerturbedGrid
end
