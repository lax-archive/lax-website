-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Walk.Basic
import Mathlib.Data.Set.Card
import Mathlib.ModelTheory.Basic

-- Lax185574.GaifmanGraph
section
namespace Lax185574.GaifmanGraph

open FirstOrder FirstOrder.Language

universe u v z

variable {L : Language.{u, v}} {V : Type z} [L.Structure V]

/-- The vertices `u` and `v` of the graph `G` are within distance `d`:
some walk from `u` to `v` has length at most `d`. -/
def WithinDist {W : Type*} (G : SimpleGraph W) (d : ℕ) (u v : W) : Prop :=
  ∃ p : G.Walk u v, p.length ≤ d

end Lax185574.GaifmanGraph
end

-- Lax185574.Clustering
section
namespace Lax185574.Clustering

open Lax185574.GaifmanGraph

variable {V : Type*}

/-- The radius `ρ` and the partition `β` of the positions are
admissible for `a` at radius `r`: entries in one block are within
distance `4ρ − 2r`, and entries in different blocks are not within
distance `4ρ + 2r`. -/
def Admissible (G : SimpleGraph V) (r : ℕ) {ℓ : ℕ} (a : Fin ℓ → V) (ρ : ℕ)
    (β : Fin ℓ → Fin ℓ) : Prop :=
  ∀ i j, (β i = β j → WithinDist G (4 * ρ - 2 * r) (a i) (a j)) ∧
    (β i ≠ β j → ¬ WithinDist G (4 * ρ + 2 * r) (a i) (a j))

end Lax185574.Clustering
end
