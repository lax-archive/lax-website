-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Finite
import Mathlib.Data.Finset.Lattice.Fold
import Mathlib.Data.Finset.Prod
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.List.OfFn
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card
import Mathlib.Data.ZMod.Basic
import Mathlib.LinearAlgebra.Matrix.Rank
import Mathlib.Order.Lattice.Nat

-- Lax228581.TwinWidth
section
namespace Lax228581.TwinWidth

/-- Two vertex sets are homogeneous in `G`: either every pair of vertices
across them is adjacent, or none is. -/
def Homogeneous {V : Type} (G : SimpleGraph V) (A B : Finset V) : Prop :=
  (∀ a ∈ A, ∀ b ∈ B, G.Adj a b) ∨ (∀ a ∈ A, ∀ b ∈ B, ¬ G.Adj a b)

end Lax228581.TwinWidth
end

-- Lax528502.Fringes
section
namespace Lax528502.Fringes

open Lax228581.TwinWidth

variable {V : Type} [Fintype V] [DecidableEq V] (G : SimpleGraph V)

/-- Red adjacency at a partition. -/
def Red (P : Finset (Finset V)) (A B : Finset V) : Prop :=
  A ∈ P ∧ B ∈ P ∧ A ≠ B ∧ ¬ Homogeneous G A B

/-- The two other red neighbors are distinct and nonadjacent precisely in
the path and long-cycle cases of a red graph of maximum degree 2. -/
def Selected (P : Finset (Finset V)) (B C : Finset V) : Prop :=
  Red G P B C ∧ ∃ A D, Red G P A B ∧ Red G P C D ∧
    A ≠ C ∧ B ≠ D ∧ A ≠ D ∧ ¬ Red G P A D

end Lax528502.Fringes
end
