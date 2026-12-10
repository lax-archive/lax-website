-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Logic.Equiv.Fin.Basic
import Mathlib.SetTheory.Cardinal.Finite

-- Lax119563.ColoredGraphs
section
namespace Lax119563.ColoredGraphs

/-- A *colored graph* on the vertex set `{0, …, n-1}`, with colors in `ℕ`. -/
structure ColoredGraph where
  /-- The number of vertices. -/
  n : ℕ
  /-- The underlying simple graph; `graph.Adj p q` means that `pq` is an edge. -/
  graph : SimpleGraph (Fin n)
  /-- The vertex coloring. -/
  color : Fin n → ℕ

end Lax119563.ColoredGraphs
end

-- Lax119563.PebbleGame
section
open Lax119563.ColoredGraphs

namespace Lax119563.PebbleGame

/-- A game state of the `m`-pebble game: the pebble pairs currently placed. -/
abbrev GameState (m : ℕ) (G H : ColoredGraph) := Fin m → Option (Fin G.n × Fin H.n)

/-- The placed pebble pairs `p_i ↦ q_i` form a partial isomorphism. -/
def IsPartialIso {m : ℕ} (G H : ColoredGraph) (S : GameState m G H) : Prop :=
  ∀ i j : Fin m, ∀ p q p' q', S i = some (p, q) → S j = some (p', q') →
    (p = p' ↔ q = q') ∧ (G.graph.Adj p p' ↔ H.graph.Adj q q') ∧ G.color p = H.color q

/-- Duplicator survives `r` further rounds of `BP_m(G, H)` from the game state `S`. -/
def SurvivesFrom {m : ℕ} (G H : ColoredGraph) : ℕ → GameState m G H → Prop
  | 0, _ => True
  | r + 1, S => ∀ i : Fin m, ∃ f : Fin G.n ≃ Fin H.n, ∀ p : Fin G.n,
      IsPartialIso G H (Function.update S i (some (p, f p))) ∧
        SurvivesFrom G H r (Function.update S i (some (p, f p)))

/-- Duplicator survives `r` rounds of `BP_m(G, H)`, started in the empty game state. -/
def DuplicatorSurvives (m r : ℕ) (G H : ColoredGraph) : Prop :=
  G.n = H.n ∧ SurvivesFrom (m := m) G H r (fun _ => none)

/-- Spoiler wins `BP_m(G, H)` within `r` rounds. -/
def SpoilerWinsWithin (m r : ℕ) (G H : ColoredGraph) : Prop :=
  ¬ DuplicatorSurvives m r G H

end Lax119563.PebbleGame
end
