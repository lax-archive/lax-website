-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.Ring.Int
import Mathlib.Algebra.Polynomial.Coeff
import Mathlib.Analysis.Convex.Hull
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

/-- The signature `-τ`. -/
def neg : Signature where
  s l i := -τ.s l i
  sign l i := by rcases τ.sign l i with h | h <;> simp [h]
  anti l i := by rw [τ.anti]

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

-- Lax219221.OneLineHoles
section
namespace Lax219221.OneLineHoles

open Lax219221.Signatures Lax219221.Position Finset Polynomial

/-- An upper chain over `0 t`, given by the set `S` of its interior vertices: they lie above
`0 t`, and every number above `0 t` lies above every pair of elements of `S ∪ {0, t}` which
encloses it. -/
def UpperChain (K : Kind) (τ : Signature) (t : ℤ) (S : Finset ℤ) : Prop :=
  (∀ k ∈ S, 0 < k ∧ k < t ∧ Above K τ 0 k t) ∧
  ∀ k, 0 < k → k < t → Above K τ 0 k t →
    ∀ p ∈ insert 0 (insert t S), ∀ q ∈ insert 0 (insert t S), p < k → k < q → Above K τ p k q

open Classical in
/-- The family of all upper chains. -/
noncomputable def upChains (K : Kind) (τ : Signature) (t : ℤ) : Finset (Finset ℤ) :=
  (Ioo 0 t).powerset.filter (UpperChain K τ t)

/-- `U_t(q)`: the sum of `q^j` over all upper chains, `j` being the number of interior
vertices. -/
noncomputable def U (K : Kind) (τ : Signature) (t : ℤ) : ℚ[X] := ∑ S ∈ upChains K τ t, X ^ S.card

/-- `L_t(q)`: the same for lower chains. These are the upper chains of the function `-f`, which
belongs to the signature `-τ`. -/
noncomputable def L (K : Kind) (τ : Signature) (t : ℤ) : ℚ[X] := U K τ.neg t

end Lax219221.OneLineHoles
end
