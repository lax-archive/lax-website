-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Finprod
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Group.Action.Defs
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Data.Finite.Sigma
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Lattice
import Mathlib.Data.Fintype.Pigeonhole
import Mathlib.Data.Fintype.Sort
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
import Mathlib.Order.Hom.Set
import Mathlib.Order.Lattice.Nat
import Mathlib.Order.PiLex
import Mathlib.SetTheory.Cardinal.Finite
import Mathlib.Tactic.FinCases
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

-- Lax904597.Sat
section
namespace Lax904597.Sat

open FirstOrder FirstOrder.Language FirstOrder.Language.Structure Lax904597.Problems

/-- The relation symbols of CNF instances. -/
inductive satRel : ℕ → Type where
  /-- `isClause c`: the element `c` is a clause. -/
  | isClause : satRel 1
  /-- `posIn c x`: the variable `x` occurs positively in the clause `c`. -/
  | posIn : satRel 2
  /-- `negIn c x`: the variable `x` occurs negatively in the clause `c`. -/
  | negIn : satRel 2
  deriving DecidableEq

/-- The relational language of CNF instances: a unary predicate singling out
clauses, and two binary predicates for positive and negative occurrences of a
variable in a clause. -/
def sat : Language :=
  ⟨fun _ => Empty, satRel⟩

end Lax904597.Sat
end

-- Lax366625.CountingSat
section
namespace Lax366625.CountingSat
end Lax366625.CountingSat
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

-- Lax366625.WitnessCounting
section
namespace Lax366625.WitnessCounting
end Lax366625.WitnessCounting
end

-- Lax799700.Problems
section
namespace Lax799700.Problems
end Lax799700.Problems
end

-- Lax904597.Classes
section
namespace Lax904597.Classes
end Lax904597.Classes
end

-- Lax799700.SetFamily
section
namespace Lax799700.SetFamily

open FirstOrder

open FirstOrder.Language

/-- The relation symbols of the language. -/
inductive setSystemRel : ℕ → Type where
/-- `elem a`: the element `a` belongs to the ground set. -/
  | elem : setSystemRel 1
/-- `fam a`: the element `a` is one of the sets of the family. -/
  | fam : setSystemRel 1
/-- `mem a b`: the ground element `a` belongs to the set `b`. -/
  | mem : setSystemRel 2
/-- `marked a`: the element `a` belongs to the marked set. -/
  | marked : setSystemRel 1
  deriving DecidableEq

/-- The relational language of set systems: a bipartite incidence structure
between ground elements and sets of a family, together with a marked subset of
the universe whose cardinality serves as threshold. -/
def setSystem : FirstOrder.Language :=
  ⟨fun _ => Empty, setSystemRel⟩

/-- `elem a`: the element `a` belongs to the ground set. -/
abbrev ssElem : setSystem.Relations 1 :=
  .elem

/-- `fam a`: the element `a` is one of the sets of the family. -/
abbrev ssFam : setSystem.Relations 1 :=
  .fam

/-- `mem a b`: the ground element `a` belongs to the set `b`. -/
abbrev ssMem : setSystem.Relations 2 :=
  .mem

open FirstOrder

open Language Structure

section Generic

variable {A : Type}

end Generic

section Problems

section Shorthands

variable {A : Type} [setSystem.Structure A]

/-- `elem a`: the element `a` belongs to the ground set.  -/
def SSElem {A : Type} [setSystem.Structure A] (a0 : A) : Prop :=
  FirstOrder.Language.Structure.RelMap ssElem ![a0]

/-- `fam a`: the element `a` is one of the sets of the family.  -/
def SSFam {A : Type} [setSystem.Structure A] (a0 : A) : Prop :=
  FirstOrder.Language.Structure.RelMap ssFam ![a0]

/-- `mem a b`: the ground element `a` belongs to the set `b`.  -/
def SSMem {A : Type} [setSystem.Structure A] (a0 : A) (a1 : A) : Prop :=
  FirstOrder.Language.Structure.RelMap ssMem ![a0, a1]

end Shorthands

variable (A : Type) [setSystem.Structure A]

end Problems

open Lax904597.Problems Lax904597.Classes Lax799700.Problems

end Lax799700.SetFamily
end

-- Lax859101.CountingAllSets
section
namespace Lax859101.CountingAllSets
end Lax859101.CountingAllSets
end

-- Lax859101.CountingBipartite
section
namespace Lax859101.CountingBipartite
end Lax859101.CountingBipartite
end

-- Lax859101.CountingDnf
section
namespace Lax859101.CountingDnf
end Lax859101.CountingDnf
end

-- Lax799700.NaeSat
section
namespace Lax799700.NaeSat
end Lax799700.NaeSat
end

-- Lax859101.CountingNaeSat
section
namespace Lax859101.CountingNaeSat

open Lax366625.CountingSat Lax799700.NaeSat Lax799700.SetFamily Lax904597.Sat

open FirstOrder

open Language Structure

section Problem

variable (A : Type) [sat.Structure A]

end Problem

section Split

variable (A : Type) [setSystem.Structure A]

/-- A **splitting color class**: a set of ground elements meeting every set of
the family and its complement. -/
def SplitColoring (S : A → Prop) : Prop :=
  (∀ x : A, S x → SSElem x) ∧ ∀ f : A, SSFam f →
    (∃ x : A, SSElem x ∧ SSMem x f ∧ S x) ∧ ∃ x : A, SSElem x ∧ SSMem x f ∧ ¬S x

end Split

open Lax366625.CountingProblems

end Lax859101.CountingNaeSat
end

-- Lax859101.CountingRestrictedSat
section
namespace Lax859101.CountingRestrictedSat
end Lax859101.CountingRestrictedSat
end

-- Lax859101.OneCallReductions
section
namespace Lax859101.OneCallReductions
end Lax859101.OneCallReductions
end

-- Lax859101.SubtractiveReductions
section
namespace Lax859101.SubtractiveReductions
end Lax859101.SubtractiveReductions
end

-- Lax859101.NaeSatValues
section
namespace Lax859101.NaeSatValues

open FirstOrder FirstOrder.Language FirstOrder.Language.Structure

open Lax904597.Problems Lax904597.Sat Lax799700.SetFamily

open Lax366625.CountingProblems Lax366625.CountingClasses Lax366625.WitnessCounting
    Lax366625.CountingSat

open Lax859101.OneCallReductions Lax859101.SubtractiveReductions Lax859101.CountingDnf
    Lax859101.CountingNaeSat Lax859101.CountingRestrictedSat Lax859101.CountingAllSets
        Lax859101.CountingBipartite

/-- The number counted by #Set Splitting is isomorphism-invariant. -/
axiom sharpSetSplitting_count_iso :
  ∀ {A B : Type} [Lax799700.SetFamily.setSystem.Structure A]
      [Lax799700.SetFamily.setSystem.Structure B],
    (A ≃[Lax799700.SetFamily.setSystem] B) → Nat.card
        {S : A → Prop // SplitColoring A S} = Nat.card {S : B → Prop // SplitColoring B S}

end Lax859101.NaeSatValues
end
