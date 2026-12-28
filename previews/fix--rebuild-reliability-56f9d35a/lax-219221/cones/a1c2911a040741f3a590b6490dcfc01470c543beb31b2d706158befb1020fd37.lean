-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.Ring.Int
import Mathlib.Algebra.Polynomial.Coeff
import Mathlib.Analysis.Convex.Hull
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Data.Int.Interval
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Ring
import Mathlib.Topology.Algebra.InfiniteSum.Real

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

/-- `τ_l` has the period `2^(l+1)`. -/
theorem period (l : ℕ) (i : ℤ) : τ.s l (i + 2 ^ (l + 1)) = τ.s l i := by
  have h : i + 2 ^ (l + 1) = i + 2 ^ l + 2 ^ l := by rw [pow_succ]; ring
  rw [h, τ.anti, τ.anti, neg_neg]

/-- A multiple of `2^(l+1)` does not change the sign `τ_l`. -/
theorem even_mul (l : ℕ) (i n : ℤ) : τ.s l (i + 2 ^ (l + 1) * n) = τ.s l i := by
  induction n using Int.induction_on with
  | zero => simp
  | succ n ih =>
    rw [← ih, ← τ.period l (i + 2 ^ (l + 1) * n)]; congr 1; ring
  | pred n ih =>
    rw [← ih, ← τ.period l (i + 2 ^ (l + 1) * (-n - 1))]; congr 1; ring

/-- An odd multiple of `2^l` changes the sign `τ_l`. -/
theorem odd_mul (l : ℕ) (i n : ℤ) : τ.s l (i + 2 ^ l * (2 * n + 1)) = -τ.s l i := by
  have h : i + 2 ^ l * (2 * n + 1) = i + 2 ^ l + 2 ^ (l + 1) * n := by rw [pow_succ]; ring
  rw [h, τ.even_mul, τ.anti]

/-- The signature `τ^{x,a}`, where `a = 2^r (2 n + 1)`: its signs are `τ_{r+l}(x + i a)`. -/
def restrict (x : ℤ) (r : ℕ) (n : ℤ) : Signature where
  s l i := τ.s (r + l) (x + i * (2 ^ r * (2 * n + 1)))
  sign l i := τ.sign _ _
  anti l i := by
    have h : x + (i + 2 ^ l) * (2 ^ r * (2 * n + 1))
        = x + i * (2 ^ r * (2 * n + 1)) + 2 ^ (r + l) * (2 * n + 1) := by
      rw [pow_add]; ring
    rw [h, τ.odd_mul]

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

-- Lax219221.Averages
section
namespace Lax219221.Averages

open Lax219221.Signatures Lax219221.OneLineHoles Finset Polynomial

/-- `f` has the average `m` over all `x < 2^R` and `n < 2^S`, for all large `R`, `S`. -/
def Mean₂ (f : ℕ → ℕ → ℚ[X]) (m : ℚ[X]) : Prop :=
  ∃ R₀, ∀ R ≥ R₀, ∀ S ≥ R₀,
    ∑ x ∈ range (2 ^ R), ∑ n ∈ range (2 ^ S), f x n = C (2 ^ R * 2 ^ S : ℚ) * m

/-- `E` is the average of `U_t L_t`, for functions of type `K`, over the signatures `τ^{x,a}`
with odd `a = 2 n + 1`, for every signature `τ`. -/
def HasAvg (K : Kind) (t : ℤ) (E : ℚ[X]) : Prop :=
  ∀ τ : Signature, Mean₂ (fun x n => U K (τ.restrict x 0 n) t * L K (τ.restrict x 0 n) t) E

end Lax219221.Averages
end

-- Lax219221.Constants
section
namespace Lax219221.Constants

open Real

/-- `p = 3 / π²`. -/
noncomputable def p : ℝ := 3 / π ^ 2

/-- The sum `β` of `2^(-⌊log₂ z⌋) / z²` over the odd numbers `z = 2 k + 3 ≥ 3`. -/
noncomputable def beta : ℝ :=
  ∑' k : ℕ, (1 / 2 : ℝ) ^ Nat.log 2 (2 * k + 3) / ((2 * k + 3 : ℕ) : ℝ) ^ 2

/-- The sum `γ` of `4^(-⌊log₂ z⌋) / z²` over the odd numbers `z = 2 k + 3 ≥ 3`. -/
noncomputable def gamma : ℝ :=
  ∑' k : ℕ, (1 / 4 : ℝ) ^ Nat.log 2 (2 * k + 3) / ((2 * k + 3 : ℕ) : ℝ) ^ 2

/-- The constant `c_3`. -/
noncomputable def c3 : ℝ := 5 / 3 + (2 + √3) / 27 - p * (259 / 648 + 32 / 9 * beta)

/-- The constant `c_6`. -/
noncomputable def c6 : ℝ :=
  1 / 4 + (2 + √3) / 54 - p * (260869 / 793800 + 32 / 9 * beta - 16 / 3 * gamma)

/-- The constant `c_4`. -/
noncomputable def c4 : ℝ := 2 * c3 + c6 - 3 / 2

/-- The constant `c_5`. -/
noncomputable def c5 : ℝ := c3 + 2 * c6 - 1

/-- The constants `c_k` for `k = 3, 4, 5, 6`. -/
noncomputable def c : ℕ → ℝ
  | 3 => c3
  | 4 => c4
  | 5 => c5
  | 6 => c6
  | _ => 0

end Lax219221.Constants
end

-- Lax219221.TwoLineSums
section
namespace Lax219221.TwoLineSums

/-- The function `ω`. -/
noncomputable def omega (s s' : ℝ) : ℝ := (3 * max s s' - min s s') / max s s' ^ 2

/-- The term of `Σ_{r,r'}`, `r, r' ≥ 2`, which belongs to the spans `2^e` and `2^e'`. -/
noncomputable def term (x : ℕ × ℕ) : ℝ :=
  (1 / 2) ^ x.1 * (1 / 2) ^ x.2 * omega (2 ^ x.1) (2 ^ x.2)

/-- `Σ_{r,r'}`: `r` and `r'` are the numbers of vertices on the two lines. -/
noncomputable def Sg : ℕ → ℕ → ℝ
  | 1, 2 => ∑' e : ℕ, (1 / 2 : ℝ) ^ e * omega 0 (2 ^ e)
  | 1, 3 => ∑' e : ℕ, (1 / 2 : ℝ) ^ (e + 1) * omega 0 (2 ^ (e + 1))
  | 2, 2 => ∑' x, term x
  | 2, 3 => ∑' x : ℕ × ℕ, term (x.1 + 1, x.2)
  | 3, 3 => ∑' x : ℕ × ℕ, term (x.1 + 1, x.2 + 1)
  | _, _ => 0

/-- The constants `κ_k`. -/
noncomputable def kappa : ℕ → ℝ
  | 3 => 2 * Sg 1 2 - 4
  | 4 => 2 * Sg 1 3 + Sg 2 2 - 1
  | 5 => 2 * Sg 2 3
  | 6 => Sg 3 3
  | _ => 0

end Lax219221.TwoLineSums
end

-- Lax219221.ConstantSums
section
namespace Lax219221.ConstantSums

open Lax219221.Signatures Lax219221.Averages Lax219221.TwoLineSums Lax219221.Constants Polynomial

/-- The constants `λ_k`: `1/24, 1/8, 1/8, 1/24` for `k = 3, 4, 5, 6`. -/
noncomputable def lam (k : ℕ) : ℝ := (Nat.choose 3 (k - 3) : ℝ) / 24

/-- The constants `c_k` as sums over the numbers of two-line, three-line and one-line holes. The
polynomials `E t` and `E' t` are the averages for the types `F` and `F'`. -/
axiom c_eq {E E' : ℕ → ℚ[X]} (hE : ∀ t : ℕ, 2 ≤ t → HasAvg .F t (E t))
    (hE' : ∀ t : ℕ, 2 ≤ t → HasAvg .G t (E' t)) {k : ℕ} (h3 : 3 ≤ k) (h6 : k ≤ 6) :
    (Summable fun t : ℕ => if 2 ≤ t then
      (7 / 9 * ((E t).coeff (k - 2) : ℝ) + 2 / 9 * ((E' t).coeff (k - 2) : ℝ)) / (t : ℝ) ^ 2
        else 0) ∧
    c k = p * (kappa k + lam k + ∑' t : ℕ, if 2 ≤ t then
      (7 / 9 * ((E t).coeff (k - 2) : ℝ) + 2 / 9 * ((E' t).coeff (k - 2) : ℝ)) / (t : ℝ) ^ 2
        else 0)

end Lax219221.ConstantSums
end
