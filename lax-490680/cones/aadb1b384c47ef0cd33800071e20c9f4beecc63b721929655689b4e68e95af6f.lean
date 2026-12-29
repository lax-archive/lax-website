-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Nat.Log
import Mathlib.Data.Real.Basic

-- Lax490680.Coding
section
namespace Lax490680.Coding

open Finset

open scoped Classical

abbrev Clause (B : Type) := Fin 3 → B × Bool

def Holds {B : Type} (m : B → Bool) (q : Clause B) : Prop :=
  ∃ j, m (q j).1 = (q j).2

end Lax490680.Coding
end

-- Lax490680.Sampling
section
namespace Lax490680.Sampling

open Finset Lax490680.Coding

open scoped Classical

variable {I D : Type} [Fintype I] [Fintype D]

noncomputable def support (μ : I → ℝ) : Finset I := univ.filter (fun i => 0 < μ i)

axiom install {C B : Type} (μ : C → I → ℝ) (q : C → I → Clause B)
    (mass : ∀ c, ∑ i, μ c i = 1) (pos : ∀ c i, 0 ≤ μ c i)
    (active : (B → Bool) → C → Prop)
    (Q : ℕ) (qp : 0 < Q)
    (room : ∀ c, 2 * Q * (support (μ c)).card < Fintype.card D)
    (reject : ∀ m c, active m c →
      1 / (Q : ℝ) ≤ ∑ i ∈ univ.filter (fun i => ¬Holds m (q c i)), μ c i) :
    ∃ (placed : C → D → Clause B) (faults : ℕ),
      Fintype.card D < 2 * Q * faults ∧
      (∀ m c, (∀ i, 0 < μ c i → Holds m (q c i)) → ∀ d, Holds m (placed c d)) ∧
      ∀ m c, active m c →
        ∃ bad : Finset D, faults ≤ bad.card ∧ ∀ d ∈ bad, ¬Holds m (placed c d)

end Lax490680.Sampling
end
