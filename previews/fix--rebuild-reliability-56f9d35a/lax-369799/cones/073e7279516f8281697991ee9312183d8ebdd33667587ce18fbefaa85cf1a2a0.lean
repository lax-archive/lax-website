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

def Game.IsPlay {V : Type} (G : Game V) (p : ℕ → V) : Prop :=
  ∀ n, G.edge (p n) (p (n + 1))

def Game.EveWins {V : Type} (G : Game V) (p : ℕ → V) : Prop :=
  ∃ c, ((∀ N, ∃ n, N ≤ n ∧ G.priority (p n) = c) ∧
    (∀ b, c < b → ¬ ∀ N, ∃ n, N ≤ n ∧ G.priority (p n) = b)) ∧ Even c

def Game.Legal {V : Type} (G : Game V) (eve : Bool) (f : V → V) : Prop :=
  ∀ v, (G.eve v ↔ eve = true) → G.edge v (f v)

def Game.Consistent {V : Type} (G : Game V) (eve : Bool)
    (f : V → V) (p : ℕ → V) : Prop :=
  ∀ n, (G.eve (p n) ↔ eve = true) → p (n + 1) = f (p n)

def Game.WinsFrom {V : Type} (G : Game V) (eve : Bool) (f : V → V) (v : V) : Prop :=
  ∀ p, G.IsPlay p → p 0 = v → G.Consistent eve f p → (G.EveWins p ↔ eve = true)

end Lax369799.FiniteParityGames
end

-- Lax369799.ParityWinningRegions
section
namespace Lax369799.ParityWinningRegions

open FiniteParityGames

def Winning {V : Type} (G : Game V) (player : Bool) (v : V) : Prop :=
  ∃ f, G.Legal player f ∧ G.WinsFrom player f v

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

axiom winning {V W : Type} [Finite W] (G : Game V) (H : Game W) (R : V → W → Prop)
    (s : Simulation G H R) (v : V) (w : W) (hR : R v w)
    (h : Winning G true v) : Winning H true w

end Lax369799.ParityGameSimulation
end
