-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Group.Nat.Even
import Mathlib.Data.Fintype.Basic

-- Lax369799.FiniteParityGames
section
namespace Lax369799.FiniteParityGames

structure Game (V : Type) where
  eve : V → Prop
  edge : V → V → Prop
  priority : V → ℕ
  total : ∀ v, ∃ w, edge v w

def Game.EveWins {V : Type} (G : Game V) (p : ℕ → V) : Prop :=
  ∃ c, ((∀ N, ∃ n, N ≤ n ∧ G.priority (p n) = c) ∧
    (∀ b, c < b → ¬ ∀ N, ∃ n, N ≤ n ∧ G.priority (p n) = b)) ∧ Even c

end Lax369799.FiniteParityGames
end
