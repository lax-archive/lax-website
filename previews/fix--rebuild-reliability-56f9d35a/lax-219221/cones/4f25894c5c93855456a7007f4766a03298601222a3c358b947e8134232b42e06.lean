-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.Ring.Int
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Data.Int.Interval
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Ring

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

end Lax219221.Position
end

-- Lax219221.OpenPairs
section
namespace Lax219221.OpenPairs

open Lax219221.Signatures Lax219221.Position

/-- `i` belongs to the class `K_e`. -/
def InK (τ : Signature) (e : ℕ) (i : ℤ) : Prop := ∀ l < e, τ.s l i = -1

/-- The pair `i < j` is open down: every number between lies above it. -/
def OpenDown (K : Kind) (τ : Signature) (i j : ℤ) : Prop := ∀ k, i < k → k < j → Above K τ i k j

end Lax219221.OpenPairs
end

-- Lax219221.Caps
section
namespace Lax219221.Caps

open Lax219221.Signatures Lax219221.Position Lax219221.OpenPairs

/-- `S` is an open-down cap: every number between two elements of `S` lies above this pair. -/
def IsCap (K : Kind) (τ : Signature) (S : Set ℤ) : Prop :=
  ∀ i ∈ S, ∀ j ∈ S, i < j → OpenDown K τ i j

/-- The caps with three elements. -/
axiom cap_three (K : Kind) (τ : Signature) {i j k : ℤ} (h : i < j) (h' : j < k) :
    IsCap K τ {i, j, k} ↔
      ∃ e : ℕ, j = i + 2 ^ e ∧ k = i + 2 ^ (e + 1) ∧ InK τ (e + 1) i

end Lax219221.Caps
end
