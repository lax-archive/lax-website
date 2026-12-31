-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Group.Defs
import Mathlib.Analysis.Convex.Hull
import Mathlib.Analysis.SpecialFunctions.Log.Base
import Mathlib.Analysis.SpecialFunctions.Log.NegMulLog
import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Maps
import Mathlib.Combinatorics.SimpleGraph.Sum
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Finite.Sum
import Mathlib.Data.Finset.Sort
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.List.OfFn
import Mathlib.Data.NNReal.Basic
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Nat.Pairing
import Mathlib.Data.Rat.Floor
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Basic
import Mathlib.Data.Set.Card
import Mathlib.Tactic.DeriveFintype

-- Lax633021.Entropy
section
namespace Lax633021.Entropy

/-- Entropy measured with natural logarithms. -/
noncomputable def naturalEntropy {n : ℕ} (π : Fin n → ℝ) : ℝ :=
  ∑ v, Real.negMulLog (π v)

/-- Shannon entropy in bits. -/
noncomputable def entropy {n : ℕ} (π : Fin n → ℝ) : ℝ :=
  naturalEntropy π / Real.log 2

/-- Total product probability of ordered adjacent vertex pairs. -/
noncomputable def adjacencyMass {n : ℕ} (G : SimpleGraph (Fin n))
    [DecidableRel G.Adj] (π : Fin n → ℝ) : ℝ :=
  ∑ u, ∑ v, if G.Adj u v then π u * π v else 0

/-- Sum of endpoint-cost products over unordered edges. -/
noncomputable def edgeCost {n : ℕ} (G : SimpleGraph (Fin n))
    [DecidableRel G.Adj] (x : Fin n → ℝ) : ℝ :=
  adjacencyMass G x / 2

end Lax633021.Entropy
end

-- Lax633021.WeightedConditioning
section
namespace Lax633021.WeightedConditioning
end Lax633021.WeightedConditioning
end

-- Lax633021.CMSO
section
namespace Lax633021.CMSO
end Lax633021.CMSO
end

-- Lax633021.InterfaceTypes
section
namespace Lax633021.InterfaceTypes

open CMSO

structure Side (b : ℕ) where
  V : Type
  [finite : Finite V]
  vertex : V → Prop
  incident : V → V → Prop
  mark : V → Fin b → Prop

attribute [instance] Side.finite

variable {b : ℕ}

end Lax633021.InterfaceTypes
end

-- Lax633021.BoundaryPieces
section
namespace Lax633021.BoundaryPieces

open CMSO

structure Piece (b : ℕ) where
  V : Type
  [finite : Finite V]
  graph : SimpleGraph V
  label : Fin b ↪ V

attribute [instance] Piece.finite

variable {b : ℕ}

end Lax633021.BoundaryPieces
end

-- Lax633021.LinearPieces
section
namespace Lax633021.LinearPieces
end Lax633021.LinearPieces
end

-- Lax633021.BoundaryTables
section
namespace Lax633021.BoundaryTables

open BoundaryPieces LinearPieces CMSO

structure Context (b : ℕ) where
  V : Type
  [finite : Finite V]
  graph : SimpleGraph V
  edges : Fin b → V → Prop

attribute [instance] Context.finite

variable {b m : ℕ}

end Lax633021.BoundaryTables
end

-- Lax633021.LinearRelaxation
section
namespace Lax633021.LinearRelaxation

/-- The coordinate sets of the level-`r` relaxation. -/
abbrev Coordinate (n r : ℕ) := {A : Finset (Fin n) // A.card ≤ r + 2}

/-- A vector with precisely the coordinates used by the relaxation. -/
abbrev MomentVector (n r : ℕ) := Coordinate n r → ℝ

/-- Read a coordinate, returning zero outside the truncated coordinate domain. -/
def value {n r : ℕ} (y : MomentVector n r) (A : Finset (Fin n)) : ℝ :=
  if h : A.card ≤ r + 2 then y ⟨A, h⟩ else 0

end Lax633021.LinearRelaxation
end

-- Lax633021.ComponentTable
section
namespace Lax633021.ComponentTable

variable {n m : ℕ} {Q : Type} [AddCommMonoid Q]

abbrev SetOfVertices (n : ℕ) := Finset (Fin n)

def mass (w : Fin n → ℕ) (S : SetOfVertices n) := ∑ v ∈ S, w v

def join (S : Fin m → SetOfVertices n) := Finset.univ.biUnion S

/-- The free sets in the children are disjoint from the new boundary. -/
structure Table (n m : ℕ) (Q : Type) [AddCommMonoid Q]
    (ok : SetOfVertices n → Prop) where
  heavy : SetOfVertices n
  part : Fin m → SetOfVertices n
  separate : ∀ i j, i ≠ j → Disjoint (part i) (part j)
  outside : ∀ i, Disjoint heavy (part i)
  state : Fin m → SetOfVertices n → Q
  tests : Set (Q → Prop)
  accepts : Q → Prop
  parent_test : accepts ∈ tests
  decode : ∀ S, (∀ i, S i ⊆ part i) →
    (ok (heavy ∪ join S) ↔ accepts (∑ i, state i (S i)))
  refs : Finset Q
  covers : ∀ J, ok J → heavy ⊆ J → ∀ i, state i (J ∩ part i) ∈ refs

variable {ok : SetOfVertices n → Prop} (B : Table n m Q ok)

end Lax633021.ComponentTable
end

-- Lax633021.GraphTables
section
namespace Lax633021.GraphTables

open ComponentTable BoundaryTables CMSO

variable {n : ℕ}

noncomputable def port (B : SetOfVertices n) (i : Fin B.card) : Fin n :=
  (B.orderIsoOfFin rfl i).val

end Lax633021.GraphTables
end

-- Lax633021.WeightedCuts
section
namespace Lax633021.WeightedCuts

open ComponentTable Lax633021.LinearRelaxation

variable {n : ℕ}

noncomputable def score (w : Fin n → ℕ) (W A : SetOfVertices n)
    {l : ℕ} (z : MomentVector n l) :=
  ∑ v ∈ W, (w v : ℝ) * value z (insert v A)

end Lax633021.WeightedCuts
end

-- Lax633021.HeavyVertices
section
namespace Lax633021.HeavyVertices

open ComponentTable WeightedCuts Lax633021.LinearRelaxation

variable {n l : ℕ}

structure Query (w : Fin n → ℕ) (k β : ℕ) (U L : SetOfVertices n)
    (y : MomentVector n l) : Prop where
  target : 0 < k
  positive : 0 < β
  level : β ≤ l
  lights : L ⊆ U
  heavy : ∀ v ∈ U \ L, k < β * w v
  base : value y ∅ = 1
  nonneg : ∀ A, A ⊆ U → A.card ≤ l + 2 → 0 ≤ value y A
  mono : ∀ A, A ⊆ U → A.card ≤ l + 1 → ∀ v ∈ U, value y (insert v A) ≤ value y A
  total : ∀ A, A ⊆ U → A.card ≤ l + 1 → score w U A y = (k : ℝ) * value y A

def Candidate (β : ℕ) (U L : SetOfVertices n) (y : MomentVector n l)
    (T : SetOfVertices n) : Prop := T ⊆ U \ L ∧ T.card ≤ β ∧ 0 < value y T

def Saturated (β : ℕ) (U L : SetOfVertices n) (y : MomentVector n l)
    (T : SetOfVertices n) : Prop :=
  Candidate β U L y T ∧ ∀ v ∈ (U \ L) \ T, value y (insert v T) = 0

end Lax633021.HeavyVertices
end

-- Lax633021.WeightedRelaxation
section
namespace Lax633021.WeightedRelaxation

open ComponentTable WeightedCuts HeavyVertices GraphTables BoundaryTables CMSO

open Lax633021.LinearRelaxation

variable {n l : ℕ}

noncomputable def pairs (G : SimpleGraph (Fin n)) [DecidableRel G.Adj]
    (w : Fin n → ℕ) (L A : SetOfVertices n) (y : MomentVector n l) :=
  ∑ v ∈ L, ∑ u ∈ L, if G.Adj u v then
    (w u : ℝ) * w v * value y (insert u (insert v A)) else 0

def Sparse (G : SimpleGraph (Fin n)) [DecidableRel G.Adj]
    (r : ℕ) (w : Fin n → ℕ) (k β : ℕ) (U L : SetOfVertices n) (y : MomentVector n l) :=
  ∀ A : SetOfVertices n, A ⊆ U → A.card ≤ l →
    (β : ℝ) * pairs G w L A y ≤ 2 * r * k * score w L A y

end Lax633021.WeightedRelaxation
end

-- Lax633021.FractionalCosts
section
namespace Lax633021.FractionalCosts

open ComponentTable WeightedCuts HeavyVertices GraphTables WeightedRelaxation WeightedConditioning

open Lax633021.LinearRelaxation Lax633021.Entropy

variable {n l : ℕ}

noncomputable def vector (w : Fin n → ℕ) (β k : ℕ) (L A : SetOfVertices n)
    (y : MomentVector n l) (i : Fin L.card) :=
  let v := port L i
  (β : ℝ) / k * w v * value y (insert v A) / value y A

axiom select (G : SimpleGraph (Fin n)) [DecidableRel G.Adj]
    (r p s β k : ℕ) (w : Fin n → ℕ) (U L T : SetOfVertices n)
    (y : MomentVector n l) (level : β + s ≤ l)
    (q : Query w k β U L y) (sp : Sparse G r w k β U L y)
    (light : ∀ v ∈ L, 0 < w v ∧ β * w v ≤ k) (sat : Saturated β U L y T)
    (hp : 2 ≤ p) (depth : 2 * (p : ℝ) * Real.logb 2 L.card ≤ s)
    (large : 4 * (r + 1 : ℝ) * p < (β : ℝ) / k * ((k : ℝ) - mass w T)) :
    let κ := (β : ℝ) / k * ((k : ℝ) - mass w T)
    ∃ A : SetOfVertices n, T ⊆ A ∧ A ⊆ U ∧ A.card ≤ l ∧ 0 < value y A ∧
      let x := vector w β k L A y
      (∀ v, 0 ≤ x v ∧ x v ≤ 1) ∧ (∑ v, x v) = κ ∧
        edgeCost (G.comap (port L)) x ≤ κ ^ 2 / p

end Lax633021.FractionalCosts
end
