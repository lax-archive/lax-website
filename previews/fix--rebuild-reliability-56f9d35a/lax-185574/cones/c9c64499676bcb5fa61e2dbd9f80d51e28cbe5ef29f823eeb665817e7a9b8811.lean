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

/-- **Clustering.** Some admissible radius lies between `r` and
`9^(ℓ−1) r`, and every admissible pair detects the vertices of a set `X`
far from `a`: by vertices at bounded distance, or by counting a maximal
scattered subset of `X`. -/
axiom clustering [Finite V] (G : SimpleGraph V) (r ℓ : ℕ) (hℓ : 1 ≤ ℓ) (a : Fin ℓ → V) :
    (∃ ρ β, r ≤ ρ ∧ ρ ≤ 9 ^ (ℓ - 1) * r ∧ Admissible G r a ρ β) ∧
    ∀ ρ β, r ≤ ρ → Admissible G r a ρ β →
      ∀ (X S : Set V) (H : ℕ), S ⊆ X →
        (∀ x ∈ S, ∀ y ∈ S, x ≠ y → ¬ WithinDist G (4 * ρ) x y) →
        (∀ x ∈ X, ∃ y ∈ S, WithinDist G (4 * ρ) x y) →
        4 * ρ + r ≤ H →
        ((∃ x ∈ X, ∀ i, ¬ WithinDist G r (a i) x) ↔
          (∃ x ∈ X, (∀ i, ¬ WithinDist G r (a i) x) ∧ ∃ i, WithinDist G H (a i) x) ∨
          (β '' {i | ∃ x ∈ X, WithinDist G r (a i) x}).ncard < S.ncard)

end Lax185574.Clustering
end
