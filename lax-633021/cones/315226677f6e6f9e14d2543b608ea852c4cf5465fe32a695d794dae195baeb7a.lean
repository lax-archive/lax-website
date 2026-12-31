-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Analysis.Convex.Hull
import Mathlib.Analysis.SpecialFunctions.Log.Base
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Log.NegMulLog
import Mathlib.Analysis.SpecialFunctions.Pow.NthRootLemmas
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Connectivity.Connected
import Mathlib.Combinatorics.SimpleGraph.DegreeSum
import Mathlib.Combinatorics.SimpleGraph.DeleteEdges
import Mathlib.Combinatorics.SimpleGraph.Finite
import Mathlib.Combinatorics.SimpleGraph.Maps
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Finsupp.Defs
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.Fin
import Mathlib.Data.List.Basic
import Mathlib.Data.List.Chain
import Mathlib.Data.List.Count
import Mathlib.Data.NNRat.Lemmas
import Mathlib.Data.NNReal.Basic
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Nat.Log
import Mathlib.Data.Rat.Floor
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Card
import Mathlib.Logic.Equiv.Prod
import Mathlib.Tactic.DeriveFintype

-- Lax633021.GraphClasses
section
namespace Lax633021.GraphClasses

/-- A class of finite simple graphs, represented on numbered vertex sets. -/
abbrev GraphClass := (n : ℕ) → Set (SimpleGraph (Fin n))

/-- Every graph that embeds as an induced subgraph of a member also belongs. -/
def IsHereditary (C : GraphClass) : Prop :=
  ∀ (m n : ℕ) (H : SimpleGraph (Fin m)) (G : SimpleGraph (Fin n)),
    G ∈ C n → Nonempty (H ↪g G) → H ∈ C m

end Lax633021.GraphClasses
end

-- Lax633021.EdgeSublinearSeparators
section
namespace Lax633021.EdgeSublinearSeparators

open GraphClasses

/-- Each component after deleting `S` contains at most two thirds of the vertices. -/
def IsBalancedSeparator {n : ℕ} (G : SimpleGraph (Fin n))
    (S : Finset (Fin n)) : Prop :=
  ∀ K : (G.induce (↑S : Set (Fin n))ᶜ).ConnectedComponent,
    3 * K.supp.ncard ≤ 2 * n

/-- A uniform separator bound sublinear in the number of edges. -/
def HasStronglyEdgeSublinearSeparators (C : GraphClass) : Prop :=
  ∃ (b c : ℝ), 0 ≤ b ∧ b < 1 ∧ 0 < c ∧
    ∀ (n : ℕ) (G : SimpleGraph (Fin n)), G ∈ C n →
      ∃ S : Finset (Fin n), IsBalancedSeparator G S ∧
        (S.card : ℝ) ≤ c * Real.rpow ((G.edgeSet.ncard : ℝ) + 1) b

end Lax633021.EdgeSublinearSeparators
end

-- Lax633021.ConflictClasses
section
namespace Lax633021.ConflictClasses

open Lax633021.GraphClasses Lax633021.EdgeSublinearSeparators

variable {m n : ℕ}

structure Projects (H : SimpleGraph (Fin m)) (G : SimpleGraph (Fin n)) (r : ℕ)
    (f : Fin m → Fin n) (P : Fin m → Finset (Fin n)) : Prop where
  size : ∀ x, (P x).card ≤ r
  clique : ∀ x y, x ≠ y → f x = f y → H.Adj x y
  host : ∀ x y, H.Adj x y → f x = f y ∨ G.Adj (f x) (f y)
  exception : ∀ x y, G.Adj (f x) (f y) → H.Adj x y ∨ f y ∈ P x ∨ f x ∈ P y

def choices (C : GraphClass) (r : ℕ) : GraphClass := fun _ H =>
  ∃ n, ∃ G ∈ C n, ∃ f P, Projects H G r f P

axiom closed (C : GraphClass) (hereditary : IsHereditary C)
    (separators : HasStronglyEdgeSublinearSeparators C) (r : ℕ) :
    IsHereditary (choices C r) ∧ HasStronglyEdgeSublinearSeparators (choices C r)

end Lax633021.ConflictClasses
end
