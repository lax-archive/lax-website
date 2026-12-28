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

end Lax369799.WordParity
end

-- Lax369799.PeriodicPaths
section
namespace Lax369799.PeriodicPaths

def UltimatelyPeriodic {Q : Type} (r : ℕ → Q) : Prop :=
  ∃ N p, 0 < p ∧ ∀ n, N ≤ n → r (n + p) = r n

axiom periodic_witness {Q : Type} [Finite Q] (R : Q → Q → Prop)
    (priority : Q → ℕ) (r : ℕ → Q) (hr : ∀ n, R (r n) (r (n + 1)))
    (c : ℕ) (hc : WordParity.LeastRecurring (fun n => priority (r n)) c) :
    ∃ s : ℕ → Q, s 0 = r 0 ∧ (∀ n, R (s n) (s (n + 1))) ∧
      UltimatelyPeriodic s ∧ WordParity.LeastRecurring (fun n => priority (s n)) c

end Lax369799.PeriodicPaths
end
