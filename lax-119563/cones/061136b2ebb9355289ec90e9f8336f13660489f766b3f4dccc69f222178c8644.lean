-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Multiset.Basic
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

/-- Duplicator wins `BP_m(G, H)`. -/
def DuplicatorWins (m : ℕ) (G H : ColoredGraph) : Prop :=
  ∀ r, DuplicatorSurvives m r G H

end Lax119563.PebbleGame
end

-- Lax119563.WeisfeilerLeman
section
open Lax119563.ColoredGraphs

namespace Lax119563.WeisfeilerLeman

/-- The atomic type of a `k`-tuple: which entries are equal, which entries are adjacent,
and the colors of the entries. -/
structure AtomicType (k : ℕ) where
  eq : Fin k → Fin k → Bool
  adj : Fin k → Fin k → Bool
  color : Fin k → ℕ

open Classical in
/-- The atomic type `atp_G(p̄)` of a tuple of vertices. -/
noncomputable def atp (G : ColoredGraph) {k : ℕ} (p : Fin k → Fin G.n) : AtomicType k :=
    { eq := fun i j => decide (p i = p j)
      adj := fun i j => decide (G.graph.Adj (p i) (p j))
      color := fun i => G.color (p i) }

/-- The colors used by `k`-WL in round `r`. -/
def Color (k : ℕ) : ℕ → Type
  | 0 => AtomicType k
  | r + 1 => Color k r × Multiset (Fin k → Color k r)

/-- The coloring `χ^{(r)}_k[G]` of `k`-tuples computed by `k`-WL in round `r`.
The tuple `Function.update p i q` is `p̄[q/i]`. -/
noncomputable def color (G : ColoredGraph) {k : ℕ} : (r : ℕ) → (Fin k → Fin G.n) → Color k r
  | 0, p => atp G p
  | r + 1, p =>
      (color G r p,
        (Finset.univ : Finset (Fin G.n)).val.map fun q i => color G r (Function.update p i q))

/-- `k`-WL distinguishes `G` and `H` after `r` rounds: some color of round `r` occurs a
different number of times among the `k`-tuples of `G` and of `H`. -/
def DistinguishesAfter (k r : ℕ) (G H : ColoredGraph) : Prop :=
  ∃ c : Color k r,
    Nat.card {p : Fin k → Fin G.n // color G r p = c} ≠
      Nat.card {q : Fin k → Fin H.n // color H r q = c}

/-- `k`-WL distinguishes `G` and `H`. -/
def Distinguishes (k : ℕ) (G H : ColoredGraph) : Prop :=
  ∃ r, DistinguishesAfter k r G H

end Lax119563.WeisfeilerLeman
end

-- Lax119563.GameCharacterization
section
open Lax119563.ColoredGraphs Lax119563.WeisfeilerLeman Lax119563.PebbleGame

namespace Lax119563.GameCharacterization

/-- Duplicator wins `BP_{k+1}(G, H)` if and only if `k`-WL does not distinguish `G` and `H`. -/
axiom duplicatorWins_iff {k : ℕ} (hk : 2 ≤ k) (G H : ColoredGraph) :
    DuplicatorWins (k + 1) G H ↔ ¬ Distinguishes k G H

end Lax119563.GameCharacterization
end
