-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.List.Basic
import Mathlib.Algebra.Group.Action.Defs
import Mathlib.Algebra.Group.Nat.Defs
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Finite.Card
import Mathlib.Data.List.FinRange
import Mathlib.Data.List.OfFn
import Mathlib.Logic.Equiv.Fin.Basic
import Mathlib.ModelTheory.Complexity
import Mathlib.ModelTheory.Semantics
import Mathlib.ModelTheory.Syntax
import Mathlib.Tactic.FinCases

-- Lax751879.OrderedStructures
section
namespace Lax751879.OrderedStructures

abbrev Vocabulary := List Nat

/-- Relation symbols are numbered in the order of the vocabulary. -/
abbrev Symbol (σ : Vocabulary) := Fin σ.length

structure OrderedStructure (σ : Vocabulary) where
  size : Nat
  relation : (r : Symbol σ) → (Fin (σ.get r) → Fin size) → Bool

structure PointedStructure (σ : Vocabulary) (k : Nat) where
  structureValue : OrderedStructure σ
  tuple : Fin k → Fin structureValue.size

abbrev Query (σ : Vocabulary) (k : Nat) := PointedStructure σ k → Prop

end Lax751879.OrderedStructures
end

-- Lax904597.Problems
section
namespace Lax904597.Problems

open FirstOrder FirstOrder.Language

/-- A decision problem: an isomorphism-closed property of `L`-structures,
whose yes-instances are the `L`-structures satisfying it. -/
structure DecisionProblem (L : Language.{0, 0}) [L.IsRelational] where
  /-- The predicate: `P A` (through the function coercion) states that the
  structure `A` is a yes-instance. -/
  Holds : ∀ (A : Type) [L.Structure A], Prop
  /-- Decision problems do not distinguish isomorphic structures. -/
  iso_invariant : ∀ {A B : Type} [L.Structure A] [L.Structure B],
    (A ≃[L] B) → (Holds A ↔ Holds B)

namespace DecisionProblem

variable {L : Language.{0, 0}} [L.IsRelational]

end DecisionProblem

end Lax904597.Problems
end

-- Lax751879.StructureEncoding
section
namespace Lax751879.StructureEncoding
end Lax751879.StructureEncoding

namespace Lax751879.StructureEncoding.tuples
end Lax751879.StructureEncoding.tuples
end

-- Lax988886.FiniteStructures
section
namespace Lax988886.FiniteStructures.Isomorphism
end Lax988886.FiniteStructures.Isomorphism

namespace Lax988886.FiniteStructures

abbrev Vocabulary := Lax751879.OrderedStructures.Vocabulary

abbrev Structure := Lax751879.OrderedStructures.OrderedStructure

abbrev Property (σ : Vocabulary) := Structure σ → Prop

end Lax988886.FiniteStructures
end

-- Lax832283.StringProblems
section
namespace Lax832283.StringProblems

open Lax751879.OrderedStructures Lax904597.Problems Lax988886.FiniteStructures

open FirstOrder

/-- An enumeration of the relation symbols of `L`, listing their arities. -/
structure FinVocab (L : Language.{0, 0}) where
  /-- The arities of the symbols, in the order of the enumeration. -/
  σ : List ℕ
  /-- The symbol of a given number, with its arity. -/
  sym : Fin σ.length ≃ Σ n, L.Relations n
  /-- The list records the arity of each symbol. -/
  arity_sym : ∀ i, (sym i).1 = σ.get i

namespace FinVocab

variable {L : Language.{0, 0}}

variable (V : FinVocab L)

/-- The number of a given symbol. -/
def toSym {n : ℕ} (R : L.Relations n) : Fin V.σ.length :=
  V.sym.symm ⟨n, R⟩

end FinVocab

open FirstOrder Language Structure

variable {L : Language.{0, 0}}

/-- Read a table of the archive's formalism as a structure of the library. -/
@[reducible]
def ofOrdered [L.IsRelational] (V : FinVocab L) (S : OrderedStructure V.σ) :
    L.Structure (Fin S.size) where
  funMap f := isEmptyElim f
  RelMap {n} R v := S.relation (V.toSym R) (v ∘ Fin.cast
    (show V.σ.get (V.toSym R) = n by rw [← V.arity_sym, FinVocab.toSym, Equiv.apply_symm_apply]))
    = true

/-- A decision problem of the library, as a property of the archive's structures. The
empty structure is a no-instance. -/
def toProperty [L.IsRelational] (V : FinVocab L) (P : DecisionProblem L) :
    Property V.σ :=
  fun S => 0 < S.size ∧ @DecisionProblem.Holds L _ P (Fin S.size) (ofOrdered V S)

/-- A decision problem of the library, as a Boolean query on ordered structures. -/
def toQuery [L.IsRelational] (V : FinVocab L) (P : DecisionProblem L) : Query V.σ 0 :=
  fun S => toProperty V P S.structureValue

end Lax832283.StringProblems
end
