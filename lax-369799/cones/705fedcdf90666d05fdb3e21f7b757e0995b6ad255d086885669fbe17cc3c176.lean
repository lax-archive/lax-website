-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Ring.Parity
import Mathlib.Computability.DFA
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Option
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Quot
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Relation
import Mathlib.SetTheory.Cardinal.Finite

-- Lax369799.RankedSystems
section
namespace Lax369799.RankedSystems

abbrev RankedSet := ℕ → Type

abbrev Symbol (A : RankedSet) := (n : ℕ) × A n

structure Presentation (A : RankedSet) (n : ℕ) (V : Type) where
  label : V → Symbol A
  initial : Set V
  root : Set V
  edge : V → ℕ → V ⊕ Fin n → Prop
  direction_valid : ∀ v d t, edge v d t → d < (label v).1

def Presentation.Step {A : RankedSet} {n : ℕ} {V : Type}
    (S : Presentation A n V) (v w : V) : Prop :=
  ∃ d, S.edge v d (.inl w)

def Presentation.Reachable {A : RankedSet} {n : ℕ} {V : Type}
    (S : Presentation A n V) (v : V) : Prop :=
  ∃ r, (r ∈ S.initial ∨ r ∈ S.root) ∧ Relation.ReflTransGen S.Step r v

structure SetSystem (A : RankedSet) (n : ℕ) where
  size : ℕ
  graph : Presentation A n (Fin size)
  reachable : ∀ v, graph.Reachable v

abbrev SetSystem.Vertex {A : RankedSet} {n : ℕ} (S : SetSystem A n) := Fin S.size

def SetSystem.Deterministic {A : RankedSet} {n : ℕ} (S : SetSystem A n) : Prop :=
  (∃ i, S.graph.initial = {i}) ∧ S.graph.root = ∅ ∧
  ∀ v d, d < (S.graph.label v).1 → ∃! t, S.graph.edge v d t

abbrev System (A : RankedSet) (n : ℕ) := {S : SetSystem A n // S.Deterministic}

end Lax369799.RankedSystems
end

-- Lax369799.FinitePresentations
section
namespace Lax369799.FinitePresentations
end Lax369799.FinitePresentations
end

-- Lax369799.FiniteContextualOrder
section
namespace Lax369799.FiniteContextualOrder
end Lax369799.FiniteContextualOrder
end

-- Lax369799.FiniteSyntacticAlgebra
section
namespace Lax369799.FiniteSyntacticAlgebra
end Lax369799.FiniteSyntacticAlgebra
end

-- Lax369799.Morphisms
section
namespace Lax369799.Morphisms
end Lax369799.Morphisms
end

-- Lax369799.Algebras
section
namespace Lax369799.Algebras
end Lax369799.Algebras
end

-- Lax369799.UnfoldAutomata
section
namespace Lax369799.UnfoldAutomata

open RankedSystems Morphisms Algebras

abbrev Rank {A : RankedSet} {n : ℕ} (S : System A n) (v : S.val.Vertex) :=
  (S.val.graph.label v).1

structure InfiniteBranch {A : RankedSet} (S : System A 0) where
  vertex : ℕ → S.val.Vertex
  direction : ∀ i, Fin (Rank S (vertex i))
  starts : vertex 0 ∈ S.val.graph.initial
  follows : ∀ i, S.val.graph.edge (vertex i) (direction i).val (.inl (vertex (i + 1)))

end Lax369799.UnfoldAutomata
end

-- Lax369799.FiniteAcceptance
section
namespace Lax369799.FiniteAcceptance
end Lax369799.FiniteAcceptance
end

-- Lax369799.ExpandedSyntacticAlgebra
section
namespace Lax369799.ExpandedSyntacticAlgebra
end Lax369799.ExpandedSyntacticAlgebra
end

-- Lax369799.ExpandedTransitions
section
namespace Lax369799.ExpandedTransitions
end Lax369799.ExpandedTransitions
end

-- Lax369799.RunBranchObservations
section
namespace Lax369799.RunBranchObservations

open RankedSystems (RankedSet System)

open FinitePresentations FiniteContextualOrder FiniteAcceptance

open FiniteSyntacticAlgebra ExpandedSyntacticAlgebra UnfoldAutomata ExpandedTransitions

/-- A finite graph describing a regular infinite branch of the input. -/
structure RegularBranch {A : RankedSet} (S : System A 0) where
  size : ℕ
  start : Fin size
  next : Fin size → Fin size
  vertex : Fin size → S.val.Vertex
  direction : ∀ i, Fin (Rank S (vertex i))
  starts : vertex start ∈ S.val.graph.initial
  follows : ∀ i, S.val.graph.edge (vertex i) (direction i).val (.inl (vertex (next i)))

end Lax369799.RunBranchObservations
end

-- Lax369799.PeriodicPaths
section
namespace Lax369799.PeriodicPaths

def UltimatelyPeriodic {Q : Type} (r : ℕ → Q) : Prop :=
  ∃ N p, 0 < p ∧ ∀ n, N ≤ n → r (n + p) = r n

end Lax369799.PeriodicPaths
end

-- Lax369799.UnfoldBranches
section
namespace Lax369799.UnfoldBranches

open RankedSystems UnfoldAutomata

def Periodic {A : RankedSet} {S : System A 0} (b : InfiniteBranch S) : Prop :=
  PeriodicPaths.UltimatelyPeriodic
    (fun n => (⟨b.vertex n, b.direction n⟩ : (v : S.val.Vertex) × Fin (Rank S v)))

end Lax369799.UnfoldBranches
end

-- Lax369799.RegularBranchWords
section
namespace Lax369799.RegularBranchWords

open RankedSystems (RankedSet System)

open UnfoldAutomata RunBranchObservations

def position {A : RankedSet} {S : System A 0} (b : RegularBranch S) : ℕ → Fin b.size
  | 0 => b.start
  | n + 1 => b.next (position b n)

def trace {A : RankedSet} {S : System A 0} (b : RegularBranch S) : InfiniteBranch S where
  vertex := fun n => b.vertex (position b n)
  direction := fun n => b.direction (position b n)
  starts := b.starts
  follows := fun n => b.follows (position b n)

axiom represents {A : RankedSet} {S : System A 0} (b : InfiniteBranch S)
    (hb : UnfoldBranches.Periodic b) :
    ∃ c : RegularBranch S, ∀ n,
      (⟨(trace c).vertex n, (trace c).direction n⟩ : (v : S.val.Vertex) × Fin (Rank S v)) =
        ⟨b.vertex n, b.direction n⟩

end Lax369799.RegularBranchWords
end
