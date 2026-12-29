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

structure Check (C R : Type) (active : R → C → Prop) (Q limit : ℕ) where
  B : Type
  I : Type
  [fiB : Fintype B]
  [fiI : Fintype I]
  bits : Fintype.card B ≤ limit
  count : Fintype.card I ≤ limit
  record : (B → Bool) → R
  μ : C → I → ℝ
  q : C → I → Clause B
  mass : ∀ c, ∑ i, μ c i = 1
  pos : ∀ c i, 0 ≤ μ c i
  honest : ∀ w, ∃ m : B → Bool, ∀ c, ¬active w c → ∀ i, 0 < μ c i → Holds m (q c i)
  reject : ∀ m c, active (record m) c →
    1 / (Q : ℝ) ≤ ∑ i ∈ univ.filter (fun i => ¬Holds m (q c i)), μ c i

end Lax490680.Coding
end
