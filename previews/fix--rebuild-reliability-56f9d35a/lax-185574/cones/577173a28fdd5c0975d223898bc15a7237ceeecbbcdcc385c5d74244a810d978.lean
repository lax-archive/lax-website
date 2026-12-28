-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Walk.Basic
import Mathlib.ModelTheory.Basic

-- Lax185574.GaifmanGraph
section
namespace Lax185574.GaifmanGraph

open FirstOrder FirstOrder.Language

universe u v z

variable {L : Language.{u, v}} {V : Type z} [L.Structure V]

variable (L) in
/-- The Gaifman graph: distinct elements are adjacent if they occur
together in a tuple of some relation. -/
def gaifmanGraph : SimpleGraph V :=
  SimpleGraph.fromRel fun a b =>
    ∃ (l : ℕ) (R : L.Relations l) (x : Fin l → V),
      Structure.RelMap R x ∧ a ∈ Set.range x ∧ b ∈ Set.range x

/-- The vertices `u` and `v` of the graph `G` are within distance `d`:
some walk from `u` to `v` has length at most `d`. -/
def WithinDist {W : Type*} (G : SimpleGraph W) (d : ℕ) (u v : W) : Prop :=
  ∃ p : G.Walk u v, p.length ≤ d

variable (L) in
/-- `Ball^A_r(ā)`: the elements within distance `r` of some entry of the
tuple `a` in the Gaifman graph. -/
def ball (r : ℕ) {k : ℕ} (a : Fin k → V) : Set V :=
  {b | ∃ i, WithinDist (gaifmanGraph L (V := V)) r (a i) b}

end Lax185574.GaifmanGraph
end
