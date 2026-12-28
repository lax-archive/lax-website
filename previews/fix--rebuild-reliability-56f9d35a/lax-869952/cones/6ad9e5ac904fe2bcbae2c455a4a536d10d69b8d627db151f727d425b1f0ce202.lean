-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Defs
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Metric
import Mathlib.Data.Real.ENatENNReal
import Mathlib.Data.Set.Card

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

-- Lax869952.GirthAtPopulationPrice
section
namespace Lax869952.GirthAtPopulationPrice

open Lax869952.NetworkCreationGame Lax869952.NashEquilibrium

open scoped NNReal BigOperators

axiom statement {n : ℕ} (s : Profile n) (α : ℝ≥0)
    (hα : (n : ℝ≥0) < α) (hne : IsNashEquilibrium α s)
    {u : Fin n} (p : (graph s).Walk u u) (hp : p.IsCycle) : 8 ≤ p.length

end Lax869952.GirthAtPopulationPrice
end
