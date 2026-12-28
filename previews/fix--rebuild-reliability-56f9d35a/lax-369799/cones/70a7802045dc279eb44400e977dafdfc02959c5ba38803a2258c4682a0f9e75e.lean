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
end Lax369799.ParityWinningRegions
end

-- Lax369799.ParityGameSimulation
section
namespace Lax369799.ParityGameSimulation

open FiniteParityGames

structure Simulation {V W : Type} (G : Game V) (H : Game W) (R : V → W → Prop) where
  owner : ∀ v w,R v w → (G.eve v ↔ H.eve w)
  priority : ∀ v w,R v w → G.priority v = H.priority w
  eve_step : ∀ v w,R v w → G.eve v → ∀ v',G.edge v v' → ∃ w',H.edge w w' ∧ R v' w'
  adam_step : ∀ v w,R v w → ¬G.eve v → ∀ w',H.edge w w' → ∃ v',G.edge v v' ∧ R v' w'

open ParityWinningRegions

end Lax369799.ParityGameSimulation
end
