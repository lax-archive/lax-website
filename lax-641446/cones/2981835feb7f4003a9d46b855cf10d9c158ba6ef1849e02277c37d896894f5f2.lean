-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.BigOperators.Expect
import Mathlib.Tactic

-- Lax641446.FiniteWeights
section
namespace Lax641446.FiniteWeights

variable {ι : Type*} [Fintype ι]

def disagree (b c : Bool) : ℝ := if b = c then 0 else 1

end Lax641446.FiniteWeights
end

-- Lax641446.SignedRectangles
section
namespace Lax641446.SignedRectangles

open Lax641446.FiniteWeights

open scoped BigOperators

noncomputable section

variable {b : ℕ}

def pair (f : Fin b → Fin b → ℝ) : ℝ := 𝔼 i, 𝔼 j, f i j

def rectError (v : Fin b → Fin b → Bool) : ℝ :=
  pair fun r c => pair fun i j =>
    disagree (v i j) (Bool.xor (v i c) (Bool.xor (v r j) (v r c)))

axiom factor (hb : 0 < b) (v : Fin b → Fin b → Bool) (symm : ∀ i j, v i j = v j i)
    (R : ℝ) (hrect : rectError v ≤ R) :
    ∃ (c : Bool) (u : Fin b → Bool),
      (pair fun i j => disagree (v i j) (Bool.xor c (Bool.xor (u i) (u j)))) ≤ 3*R

end

end Lax641446.SignedRectangles
end
