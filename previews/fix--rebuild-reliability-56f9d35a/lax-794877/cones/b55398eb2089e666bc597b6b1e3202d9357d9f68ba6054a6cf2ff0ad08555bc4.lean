-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Field
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.BigOperators.Finprod
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Pi
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Group.Action.Defs
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.Field.Basic
import Mathlib.Algebra.Order.Ring.Rat
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Finite.Sigma
import Mathlib.Data.Finset.Max
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Lattice
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Pigeonhole
import Mathlib.Data.Fintype.Sort
import Mathlib.Data.Nat.Bitwise
import Mathlib.Data.Nat.Log
import Mathlib.Data.Prod.Lex
import Mathlib.Data.Set.Card
import Mathlib.Data.Set.Finite.Lemmas
import Mathlib.Dynamics.FixedPoints.Basic
import Mathlib.Logic.Equiv.Fin.Basic
import Mathlib.Logic.Equiv.Prod
import Mathlib.ModelTheory.Complexity
import Mathlib.ModelTheory.Graph
import Mathlib.ModelTheory.Order
import Mathlib.ModelTheory.Semantics
import Mathlib.ModelTheory.Syntax
import Mathlib.Order.Basic
import Mathlib.Order.Hom.Set
import Mathlib.Order.Lattice.Nat
import Mathlib.Order.PiLex
import Mathlib.SetTheory.Cardinal.Finite
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.FinCases
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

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

-- Lax366625.CountingClasses
section
namespace Lax366625.CountingClasses
end Lax366625.CountingClasses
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

/-- An assignment of actual relations on a universe `A` to the relation
variables of a block. -/
def SOBlock.Assignment (B : SOBlock) (A : Type) : Type :=
  ∀ i : B.ι, (Fin (B.arity i) → A) → Prop

variable {L : Language.{0, 0}}

end Lax904597.SecondOrder
end

-- Lax366625.QuantitativeLogic
section
namespace Lax366625.QuantitativeLogic
end Lax366625.QuantitativeLogic
end

-- Lax366625.WitnessCounting
section
namespace Lax366625.WitnessCounting
end Lax366625.WitnessCounting
end

-- Lax794877.Queries
section
namespace Lax794877.Queries
end Lax794877.Queries
end

-- Lax794877.PossibleWorlds
section
namespace Lax794877.PossibleWorlds

open Lax904597.SecondOrder

open FirstOrder

open Language Structure

variable (L : Language.{0, 0})

/-- The block guessing a world: one relation variable per relation symbol of
the schema, of the same arity. -/
def worldBlock [Finite (Σ n, L.Relations n)] : SOBlock where
  ι := Σ n, L.Relations n
  arity := fun p => p.1

section Worlds

variable {L} [Finite (Σ n, L.Relations n)] {A : Type}

/-- The structure over the schema that a family of relations is. -/
@[reducible]
def worldStructure [L.IsRelational] (ρ : (worldBlock L).Assignment A) : L.Structure A where
  funMap f := isEmptyElim f
  RelMap := fun {n} R x => ρ ⟨n, R⟩ x

/-- The family of relations `ρ` is a **possible world** of the instance: it
contains every certain fact, and only certain or uncertain facts. -/
def IsWorld [(L.sum L).Structure A] (ρ : (worldBlock L).Assignment A) : Prop :=
  ∀ (p : Σ n, L.Relations n) (x : Fin p.1 → A),
    (RelMap (L := L.sum L) (M := A) (Sum.inl p.2) x → ρ p x) ∧
      (ρ p x → RelMap (L := L.sum L) (M := A) (Sum.inl p.2) x ∨
        RelMap (L := L.sum L) (M := A) (Sum.inr p.2) x)

end Worlds

open Lax366625.CountingProblems

end Lax794877.PossibleWorlds
end

-- Lax799700.Common
section
namespace Lax799700.Common
end Lax799700.Common
end

-- Lax904597.Machines
section
namespace Lax904597.Machines
end Lax904597.Machines
end

-- Lax794877.WeightedWorlds
section
namespace Lax794877.WeightedWorlds
end Lax794877.WeightedWorlds
end

-- Lax794877.ExampleDatabase
section
namespace Lax794877.ExampleDatabase
end Lax794877.ExampleDatabase
end

-- Lax859101.OneCallReductions
section
namespace Lax859101.OneCallReductions
end Lax859101.OneCallReductions
end

-- Lax794877.WorldsValues
section
namespace Lax794877.WorldsValues

open Lax904597.SecondOrder

open FirstOrder

open Language Structure

open Lax794877.PossibleWorlds Lax799700.Common Lax904597.SecondOrder

open FirstOrder.Language

open Lax366625.CountingProblems Lax366625.CountingClasses Lax366625.WitnessCounting
    Lax366625.QuantitativeLogic

open Lax859101.OneCallReductions Lax904597.Machines

open Lax794877.PossibleWorlds Lax794877.WeightedWorlds Lax794877.Queries Lax794877.ExampleDatabase

/-- The number of possible worlds satisfying a sentence is isomorphism-invariant. -/
axiom possibleWorlds_count_iso :
  ∀ {L : Language.{0, 0}} [Finite (Σ n, L.Relations n)] [L.IsRelational] (φ : L.Sentence)
      {A B : Type}
    [(L.sum L).Structure A] [(L.sum L).Structure B], (A ≃[L.sum L] B) →
    Nat.card {ρ : (worldBlock L).Assignment A // IsWorld ρ ∧ @Sentence.Realize L A
        (worldStructure ρ) φ} =
    Nat.card {ρ : (worldBlock L).Assignment B // IsWorld ρ ∧ @Sentence.Realize L B
        (worldStructure ρ) φ}

end Lax794877.WorldsValues
end
