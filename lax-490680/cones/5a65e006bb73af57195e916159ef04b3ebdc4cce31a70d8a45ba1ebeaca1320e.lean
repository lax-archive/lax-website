-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Real.Basic

-- Lax490680.Uniform
section
namespace Lax490680.Uniform

open Finset

open scoped Classical

noncomputable section

def flag (P : Prop) : ℝ := if P then 1 else 0

def chance {Ω : Type} [Fintype Ω] (F : Ω → Prop) : ℝ :=
  (∑ x, flag (F x)) / Fintype.card Ω

end

end Lax490680.Uniform
end

-- Lax490680.Failures
section
namespace Lax490680.Failures

open Finset Lax490680.Uniform

open scoped Classical

variable {Γ C : Type} [Fintype C] [DecidableEq C] [Fintype Γ]

def many (F : C → Γ → Prop) (h : ℕ) (g : C → Γ) : Prop :=
  h ≤ (univ.filter fun c => F c (g c)).card

axiom bound [Nonempty Γ] (F : C → Γ → Prop) (h : ℕ) {p : ℝ} (hp : 0 ≤ p)
    (low : ∀ c, chance (F c) ≤ p) :
    chance (many F h) ≤ (Fintype.card C * p)^h

end Lax490680.Failures
end
