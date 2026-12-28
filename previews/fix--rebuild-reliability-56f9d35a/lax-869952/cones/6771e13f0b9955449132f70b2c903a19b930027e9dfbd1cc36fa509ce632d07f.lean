-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Defs
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Metric
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Real.ENatENNReal
import Mathlib.Data.Set.Card

-- Lax869952.BlockGeometry
section
namespace Lax869952.BlockGeometry

variable {V : Type*} {G : SimpleGraph V}

/-- The induced two-connected vertex set, expressed in ambient walks. -/
structure TwoConnectedOn (G : SimpleGraph V) (S : Finset V) : Prop where
  card_ge_three : 3 ≤ S.card
  walk (z : V) {x y : V} (hx : x ∈ S) (hy : y ∈ S) (hxz : x ≠ z) (hyz : y ≠ z) :
    ∃ p : G.Walk x y, (∀ a ∈ p.support, a ∈ S) ∧ z ∉ p.support

/-- Maximality excludes bridge blocks. -/
structure IsBiconnectedBlock (G : SimpleGraph V) (S : Finset V) : Prop where
  twoConnected : TwoConnectedOn G S
  maximal (T : Finset V) : S ⊆ T → TwoConnectedOn G T → T ⊆ S

def blockGraph (G : SimpleGraph V) (S : Finset V) : SimpleGraph V :=
  ((⊤ : G.Subgraph).induce (↑S : Set V)).spanningCoe

def FirstEntryInto (S : Finset V) {x y : V} (p : G.Walk x y) : Prop :=
  ∀ a ∈ p.support, a ∈ S → a = y

noncomputable def blockAttachment {n : ℕ} (G : SimpleGraph (Fin n))
    (S : Finset (Fin n)) (v : Fin n) : Finset (Fin n) := by
  classical
  exact Finset.univ.filter (fun x => ∃ p : G.Walk x v, FirstEntryInto S p)

end Lax869952.BlockGeometry
end

-- Lax869952.NetworkCreationGame
section
namespace Lax869952.NetworkCreationGame

/-- The other players to which player `i` purchases edges. -/
def Strategy (n : ℕ) (i : Fin n) := { S : Set (Fin n) // i ∉ S }

/-- A choice of strategy for every player. -/
abbrev Profile (n : ℕ) := (i : Fin n) → Strategy n i

/-- The undirected network formed by all purchased edges. -/
def graph {n : ℕ} (s : Profile n) : SimpleGraph (Fin n) where
  Adj i j := j ∈ (s i).val ∨ i ∈ (s j).val
  symm := ⟨fun _ _ h => h.elim Or.inr Or.inl⟩
  loopless := ⟨fun i h => h.elim (s i).property (s i).property⟩

end Lax869952.NetworkCreationGame
end

-- Lax869952.PlayerCost
section
namespace Lax869952.PlayerCost

open Lax869952.NetworkCreationGame

open scoped BigOperators NNReal ENNReal

/-- Edge expenditure plus the sum of distances from player `i` to all players. -/
noncomputable def playerCost {n : ℕ} (α : ℝ≥0) (s : Profile n)
    (i : Fin n) : ℝ≥0∞ :=
  (α : ℝ≥0∞) * (s i).val.ncard +
    ∑ j : Fin n, ((graph s).edist i j).toENNReal

end Lax869952.PlayerCost
end

-- Lax869952.NashEquilibrium
section
namespace Lax869952.NashEquilibrium

open Lax869952.NetworkCreationGame Lax869952.PlayerCost

open scoped NNReal

/-- No unilateral replacement of a player's strategy lowers that player's cost. -/
def IsNashEquilibrium {n : ℕ} (α : ℝ≥0) (s : Profile n) : Prop :=
  ∀ (i : Fin n) (t : Profile n),
    (∀ j : Fin n, j ≠ i → t j = s j) →
      playerCost α s i ≤ playerCost α t i

end Lax869952.NashEquilibrium
end

-- Lax869952.ReceiverDeletionBound
section
namespace Lax869952.ReceiverDeletionBound

open Lax869952.NetworkCreationGame Lax869952.NashEquilibrium

open scoped NNReal BigOperators

axiom statement {n : ℕ} {S : Finset (Fin n)} (s : Profile n) (α : ℝ≥0)
    (hne : IsNashEquilibrium α s) (hS : BlockGeometry.IsBiconnectedBlock (graph s) S)
    [DecidableRel (BlockGeometry.blockGraph (graph s) S).Adj]
    (girth : ∀ {x}, (p : (graph s).Walk x x) → p.IsCycle → 8 ≤ p.length)
    {u v w : Fin n} (huv : (BlockGeometry.blockGraph (graph s) S).Adj u v)
    (hvw : (BlockGeometry.blockGraph (graph s) S).Adj v w) (huw : u ≠ w)
    (hdegree : (BlockGeometry.blockGraph (graph s) S).degree v = 2)
    (hBuy : v ∈ (s u).val)
    (c : (BlockGeometry.blockGraph (graph s) S).Walk v v) (hc : c.IsCycle) :
    (α : ℝ) + 6 ≤ 2 * ((c.length : ℝ) - 3) *
      ((BlockGeometry.blockAttachment (graph s) S v).card : ℝ)

end Lax869952.ReceiverDeletionBound
end
