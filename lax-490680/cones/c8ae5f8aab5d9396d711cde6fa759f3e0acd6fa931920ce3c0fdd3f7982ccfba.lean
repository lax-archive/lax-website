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

abbrev risk (e : ℕ) : ℝ := ((1:ℝ)/2)^e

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

end Lax490680.Failures
end

-- Lax490680.Amplification
section
namespace Lax490680.Amplification

open Lax490680.Uniform Lax490680.Failures

axiom select {Ω Γ C S : Type} [Fintype Ω] [Nonempty Ω] [Fintype Γ] [Nonempty Γ]
    [Fintype C] [DecidableEq C] [Fintype S] [DecidableEq S] {b d e h : ℕ}
    (problem : (S → C → Γ) → Ω → Prop) (spoil : Ω → Prop)
    (tail : chance spoil ≤ risk (b+1))
    (localBound : ∀ x, ¬spoil x → ∃ bad : S → C → Γ → Prop,
      (∀ s c, chance (bad s c) ≤ risk (d+e)) ∧
      ∀ π, problem π x → ∀ s, many (bad s) h (π s))
    (units : Fintype.card C ≤ 2^d) (amp : b+1 ≤ e*h*Fintype.card S) :
    ∃ π, chance (problem π) ≤ risk b

end Lax490680.Amplification
end
