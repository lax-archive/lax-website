-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Ring.Parity
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Relation

-- Lax369799.WordParity
section
namespace Lax369799.WordParity

def Recurrent (p : ℕ → ℕ) (c : ℕ) : Prop := ∀ N, ∃ n, N ≤ n ∧ p n = c

def LeastRecurring (p : ℕ → ℕ) (c : ℕ) : Prop :=
  Recurrent p c ∧ ∀ b, b < c → ∃ N, ∀ n, N ≤ n → p n ≠ b

axiom minimum_cycle {Q : Type} [Finite Q] (priority : Q → ℕ) (r : ℕ → Q)
    (c : ℕ) (hc : LeastRecurring (fun n => priority (r n)) c) (N : ℕ) :
    ∃ i j, N ≤ i ∧ i < j ∧ r i = r j ∧ priority (r i) = c ∧
      ∀ k, i ≤ k → k ≤ j → c ≤ priority (r k)

end Lax369799.WordParity
end
