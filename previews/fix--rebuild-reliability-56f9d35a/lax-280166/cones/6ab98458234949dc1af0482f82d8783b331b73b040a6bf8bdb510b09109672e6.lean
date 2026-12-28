-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Finprod
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Data.Finite.Sigma
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Lattice
import Mathlib.Data.Fintype.Pigeonhole
import Mathlib.Data.Fintype.Sort
import Mathlib.Data.Prod.Lex
import Mathlib.Data.Set.Card
import Mathlib.Data.Set.Finite.Lemmas
import Mathlib.Dynamics.FixedPoints.Basic
import Mathlib.GroupTheory.OrderOfElement
import Mathlib.GroupTheory.Perm.Cycle.Basic
import Mathlib.Logic.Equiv.Fin.Basic
import Mathlib.Logic.Equiv.Prod
import Mathlib.ModelTheory.Complexity
import Mathlib.ModelTheory.Order
import Mathlib.ModelTheory.Semantics
import Mathlib.ModelTheory.Syntax
import Mathlib.Order.Fin.Basic
import Mathlib.Order.Hom.Set
import Mathlib.Order.Lattice.Nat
import Mathlib.Order.PiLex
import Mathlib.SetTheory.Cardinal.Finite
import Mathlib.Tactic.FinCases

-- Lax904597.Problems
section
namespace Lax904597.Problems
end Lax904597.Problems
end

-- Lax366625.CountingProblems
section
namespace Lax366625.CountingProblems
end Lax366625.CountingProblems
end

-- Lax799700.Problems
section
namespace Lax799700.Problems
end Lax799700.Problems
end

-- Lax904597.SecondOrder
section
namespace Lax904597.SecondOrder

open FirstOrder FirstOrder.Language Lax904597.Problems

/-- A second-order quantifier block: finitely many relation variables, with
given arities. The index type is arbitrary rather than an initial segment of
`ℕ`, so that constructions on blocks can build their natural index types. -/
structure SOBlock : Type 1 where
  /-- The index type of the relation variables of the block. -/
  ι : Type
  /-- A block has finitely many relation variables. -/
  [ιFinite : Finite ι]
  /-- The arity of each relation variable. -/
  arity : ι → ℕ

attribute [instance] SOBlock.ιFinite

variable {L : Language.{0, 0}}

end Lax904597.SecondOrder
end

-- Lax904597.Classes
section
namespace Lax904597.Classes
end Lax904597.Classes
end

-- Lax280166.CountingCliques
section
namespace Lax280166.CountingCliques
end Lax280166.CountingCliques
end

-- Lax280166.CountingDominatingSets
section
namespace Lax280166.CountingDominatingSets
end Lax280166.CountingDominatingSets
end

-- Lax280166.CountingFeedbackSets
section
namespace Lax280166.CountingFeedbackSets
end Lax280166.CountingFeedbackSets
end

-- Lax280166.CountingHamiltonCircuits
section
namespace Lax280166.CountingHamiltonCircuits
end Lax280166.CountingHamiltonCircuits
end

-- Lax904597.Sat
section
namespace Lax904597.Sat
end Lax904597.Sat
end

-- Lax280166.CountingKnapsacks
section
namespace Lax280166.CountingKnapsacks
end Lax280166.CountingKnapsacks
end

-- Lax366625.CountingSat
section
namespace Lax366625.CountingSat
end Lax366625.CountingSat
end

-- Lax799700.ThreeSat
section
namespace Lax799700.ThreeSat
end Lax799700.ThreeSat
end

-- Lax280166.CountingSatVariants
section
namespace Lax280166.CountingSatVariants
end Lax280166.CountingSatVariants
end

-- Lax799700.SetFamily
section
namespace Lax799700.SetFamily
end Lax799700.SetFamily
end

-- Lax280166.CountingSetFamilies
section
namespace Lax280166.CountingSetFamilies
end Lax280166.CountingSetFamilies
end

-- Lax799700.Steiner
section
namespace Lax799700.Steiner

open FirstOrder

open FirstOrder.Language

/-- The relation symbols of the language. -/
inductive steinerGraphRel : ℕ → Type where
/-- `adj a b`: there is an edge between `a` and `b`. -/
  | adj : steinerGraphRel 2
/-- `terminal a`: the vertex `a` must be spanned. -/
  | terminal : steinerGraphRel 1
/-- `marked a`: the vertex `a` belongs to the marked set carrying the
  threshold. -/
  | marked : steinerGraphRel 1
  deriving DecidableEq

/-- The relational language of graphs with terminals: adjacency, a set of
terminals to be spanned, and a marked set whose cardinality is the budget of
non-terminals. -/
def steinerGraph : FirstOrder.Language :=
  ⟨fun _ => Empty, steinerGraphRel⟩

/-- `adj a b`: there is an edge between `a` and `b`. -/
abbrev stAdj : steinerGraph.Relations 2 :=
  .adj

/-- `terminal a`: the vertex `a` must be spanned. -/
abbrev stTerminal : steinerGraph.Relations 1 :=
  .terminal

/-- `marked a`: the vertex `a` belongs to the marked set carrying the
  threshold. -/
abbrev stMarked : steinerGraph.Relations 1 :=
  .marked

open FirstOrder

open Language Structure

section Connectivity

variable {A : Type}

/-- The edges available inside a chosen set: adjacency in either direction,
restricted to the set. -/
def Link (Adjp : A → A → Prop) (S : A → Prop) (a b : A) : Prop :=
  S a ∧ S b ∧ (Adjp a b ∨ Adjp b a)

/-- A set of vertices is connected if any two of its members are joined by a
path inside it. -/
def ConnectedOn (Adjp : A → A → Prop) (S : A → Prop) : Prop :=
  ∀ x y, S x → S y → Relation.ReflTransGen (Link Adjp S) x y

end Connectivity

section Generic

variable {A : Type}

variable {B : Type}

end Generic

section Problem

section Shorthands

variable {A : Type} [steinerGraph.Structure A]

/-- `adj a b`: there is an edge between `a` and `b`.  -/
def STAdj {A : Type} [steinerGraph.Structure A] (a0 : A) (a1 : A) : Prop :=
  FirstOrder.Language.Structure.RelMap stAdj ![a0, a1]

/-- `terminal a`: the vertex `a` must be spanned.  -/
def STTerminal {A : Type} [steinerGraph.Structure A] (a0 : A) : Prop :=
  FirstOrder.Language.Structure.RelMap stTerminal ![a0]

/-- `marked a`: the vertex `a` belongs to the marked set carrying the
threshold.  -/
def STMarked {A : Type} [steinerGraph.Structure A] (a0 : A) : Prop :=
  FirstOrder.Language.Structure.RelMap stMarked ![a0]

end Shorthands

variable (A : Type) [steinerGraph.Structure A]

end Problem

open Lax904597.Problems Lax904597.Classes Lax799700.Problems

end Lax799700.Steiner
end

-- Lax280166.CountingSteinerTrees
section
namespace Lax280166.CountingSteinerTrees

open Lax799700.Steiner

open FirstOrder

open Language Structure

section Generic

variable {A B : Type}

/-- The set `S` contains every terminal, is connected, and has exactly as many
non-terminals as the `Kp`-marked set has elements. -/
def SteinerOfSizeOn (Adjp : A → A → Prop) (Term Kp : A → Prop) (S : A → Prop) : Prop :=
  (∀ x, Term x → S x) ∧ ConnectedOn Adjp S ∧
    {x | S x ∧ ¬Term x}.ncard = {x | Kp x}.ncard

end Generic

section Problem

variable (A : Type) [steinerGraph.Structure A]

/-- The set `S` is a connected set containing every terminal and using exactly
as many non-terminals as the marked set has elements, in a finite graph. -/
def SteinerOfSize (S : A → Prop) : Prop :=
  Finite A ∧ SteinerOfSizeOn (fun a b : A => STAdj a b) (fun a => STTerminal a)
    (fun a => STMarked a) S

end Problem

open Lax366625.CountingProblems

end Lax280166.CountingSteinerTrees
end

-- Lax366625.CountingClasses
section
namespace Lax366625.CountingClasses
end Lax366625.CountingClasses
end

-- Lax366625.WitnessCounting
section
namespace Lax366625.WitnessCounting
end Lax366625.WitnessCounting
end

-- Lax280166.SteinerTreesValues
section
namespace Lax280166.SteinerTreesValues

open FirstOrder FirstOrder.Language

open Lax904597.Problems Lax904597.Sat

open Lax366625.CountingProblems Lax366625.CountingClasses Lax366625.WitnessCounting
    Lax366625.CountingSat

open Lax799700.ThreeSat Lax799700.SetFamily

open Lax280166.CountingSatVariants Lax280166.CountingCliques Lax280166.CountingDominatingSets
    Lax280166.CountingFeedbackSets Lax280166.CountingHamiltonCircuits Lax280166.CountingSetFamilies
        Lax280166.CountingKnapsacks Lax280166.CountingSteinerTrees

/-- The number counted by #Steiner Tree is isomorphism-invariant. -/
axiom sharpSteinerTree_count_iso :
  ∀ {A B : Type} [Lax799700.Steiner.steinerGraph.Structure A]
      [Lax799700.Steiner.steinerGraph.Structure B],
    (A ≃[Lax799700.Steiner.steinerGraph] B) → Nat.card {S : A → Prop // SteinerOfSize A S} =
        Nat.card {S : B → Prop // SteinerOfSize B S}

end Lax280166.SteinerTreesValues
end
