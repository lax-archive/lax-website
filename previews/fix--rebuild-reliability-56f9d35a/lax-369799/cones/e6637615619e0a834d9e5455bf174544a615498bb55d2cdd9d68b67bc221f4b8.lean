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

def Game.Consistent {V : Type} (G : Game V) (eve : Bool)
    (f : V → V) (p : ℕ → V) : Prop :=
  ∀ n, (G.eve (p n) ↔ eve = true) → p (n + 1) = f (p n)

end Lax369799.FiniteParityGames
end
