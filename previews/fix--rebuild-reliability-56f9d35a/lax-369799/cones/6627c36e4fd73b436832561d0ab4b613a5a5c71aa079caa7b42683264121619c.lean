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

end Lax369799.FiniteParityGames
end

-- Lax369799.ParityWinningRegions
section
namespace Lax369799.ParityWinningRegions

open FiniteParityGames

def Pre {V : Type} (G : Game V) (X : Set V) : Set V :=
  {v | (G.eve v → ∃ w, G.edge v w ∧ w ∈ X) ∧
    (¬ G.eve v → ∀ w, G.edge v w → w ∈ X)}

end Lax369799.ParityWinningRegions
end
