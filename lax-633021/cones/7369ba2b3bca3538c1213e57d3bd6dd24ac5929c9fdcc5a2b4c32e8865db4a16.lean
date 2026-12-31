-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Group.Defs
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
import Mathlib.Combinatorics.SimpleGraph.Sum
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Finite.Sum
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Max
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Finset.Sigma
import Mathlib.Data.Finset.Sort
import Mathlib.Data.Finsupp.Defs
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Fin
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.List.Basic
import Mathlib.Data.List.Chain
import Mathlib.Data.List.Count
import Mathlib.Data.List.OfFn
import Mathlib.Data.NNRat.Lemmas
import Mathlib.Data.NNReal.Basic
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Nat.Log
import Mathlib.Data.Nat.Pairing
import Mathlib.Data.Rat.Floor
import Mathlib.Data.Real.Archimedean
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Basic
import Mathlib.Data.Set.Card
import Mathlib.Logic.Equiv.Prod
import Mathlib.Tactic.DeriveFintype

-- Lax213208.Approximation
section
namespace Lax213208.Approximation
end Lax213208.Approximation
end

-- Lax633021.CMSO
section
namespace Lax633021
end Lax633021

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
namespace Lax633021
end Lax633021
end

-- Lax633021.ComponentTable
section
namespace Lax633021.ComponentTable

variable {n m : ℕ} {Q : Type} [AddCommMonoid Q]

abbrev SetOfVertices (n : ℕ) := Finset (Fin n)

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
end Lax633021.GraphTables
end

-- Lax633021.ShallowSets
section
namespace Lax633021.ShallowSets
end Lax633021.ShallowSets
end

-- Lax633021.BoundaryLabels
section
namespace Lax633021.BoundaryLabels

open GraphTables BoundaryTables ComponentTable CMSO LinearPieces ShallowSets

variable {n : ℕ}

abbrev Plan (n : ℕ) := List (SetOfVertices n)

abbrev Label (n : ℕ) := List (Plan n)

def agree (L M : Label n) := L <+: M ∨ M <+: L

end Lax633021.BoundaryLabels
end

-- Lax633021.GraphClasses
section
namespace Lax633021
end Lax633021

namespace Lax633021.GraphClasses
end Lax633021.GraphClasses
end

-- Lax633021.ConnectedBags
section
namespace Lax633021
end Lax633021
end

-- Lax633021.EdgeDeletionWidth
section
namespace Lax633021
end Lax633021
end

-- Lax633021.Entropy
section
namespace Lax633021
end Lax633021
end

-- Lax633021.VertexSplitting
section
namespace Lax633021
end Lax633021
end

-- Lax633021.WeightedIndependentSet
section
namespace Lax633021
end Lax633021

namespace Lax633021.WeightedIndependentSet
end Lax633021.WeightedIndependentSet
end

-- Lax633021.ConflictClasses
section
namespace Lax633021.ConflictClasses
end Lax633021.ConflictClasses
end

-- Lax633021.InducedSubgraph
section
namespace Lax633021.InducedSubgraph
end Lax633021.InducedSubgraph
end

-- Lax633021.WeightRounding
section
namespace Lax633021.WeightRounding
end Lax633021.WeightRounding
end

-- Lax633021.RoundedTargets
section
namespace Lax633021.RoundedTargets
end Lax633021.RoundedTargets
end

-- Lax633021.ChoiceReduction
section
namespace Lax633021.ChoiceReduction

open ComponentTable BoundaryLabels CMSO InducedSubgraph RoundedTargets ConflictClasses

open Lax633021 GraphClasses WeightedIndependentSet WeightRounding

open Lax213208.Approximation

open scoped Classical

variable {n m : ℕ}

structure Catalog (n m : ℕ) where
  source : Fin m → Fin n
  label : Fin m → Label n
  names : Fin m → SetOfVertices n

def compatible (T : Catalog n m) (i j : Fin m) :=
  agree (T.label i) (T.label j) ∧ (T.source i ∈ T.names j ∨ T.source j ∈ T.names i)

def conflict (T : Catalog n m) (G : SimpleGraph (Fin n)) : SimpleGraph (Fin m) where
  Adj i j := i ≠ j ∧ (T.source i = T.source j ∨
    (G.Adj (T.source i) (T.source j) ∧ ¬ compatible T i j))
  symm := ⟨fun _ _ h => ⟨Ne.symm h.1,h.2.imp Eq.symm (fun a => ⟨a.1.symm,
    fun f => a.2 ⟨f.1.symm,f.2.symm⟩⟩)⟩⟩
  loopless := ⟨fun _ h => h.1 rfl⟩

end Lax633021.ChoiceReduction
end
