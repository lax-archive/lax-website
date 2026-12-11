-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Finprod
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Finite.Sigma
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Lattice
import Mathlib.Data.Prod.Lex
import Mathlib.Data.Set.Card
import Mathlib.Data.Set.Finite.Lemmas
import Mathlib.Logic.Equiv.Fin.Basic
import Mathlib.Logic.Equiv.Prod
import Mathlib.ModelTheory.Complexity
import Mathlib.ModelTheory.Order
import Mathlib.ModelTheory.Semantics
import Mathlib.ModelTheory.Syntax
import Mathlib.Order.PiLex
import Mathlib.SetTheory.Cardinal.Finite
import Mathlib.Tactic.FinCases

-- Lax904597.Problems
section
namespace Lax904597.Problems
end Lax904597.Problems
end

-- Lax485149.Complement
section
namespace Lax485149.Complement
end Lax485149.Complement
end

-- Lax485149.Problems
section
namespace Lax485149.Problems
end Lax485149.Problems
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

-- Lax904597.Interpretations
section
namespace Lax904597.Interpretations
end Lax904597.Interpretations
end

-- Lax904597.Relativized
section
namespace Lax904597.Relativized
end Lax904597.Relativized
end

-- Lax904597.Classes
section
namespace Lax904597.Classes
end Lax904597.Classes
end

-- Lax535992.ClassPTIME
section
namespace Lax535992.ClassPTIME
end Lax535992.ClassPTIME
end

-- Lax904597.Machines
section
namespace Lax904597.Machines
end Lax904597.Machines
end

-- Lax564036.AlternatingMachines
section
namespace Lax564036.AlternatingMachines
end Lax564036.AlternatingMachines
end

-- Lax564036.Difference
section
namespace Lax564036.Difference
end Lax564036.Difference
end

-- Lax564036.Hierarchy
section
namespace Lax564036.Hierarchy
end Lax564036.Hierarchy
end

-- Lax564036.QuantifiedBooleanFormulas
section
namespace Lax564036.QuantifiedBooleanFormulas
end Lax564036.QuantifiedBooleanFormulas
end

-- Lax564036.SatUnsat
section
namespace Lax564036.SatUnsat
end Lax564036.SatUnsat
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

/-- `isClause c`: the element `c` is a clause. -/
abbrev satIsClause : sat.Relations 1 := .isClause

/-- `posIn c x`: the variable `x` occurs positively in the clause `c`. -/
abbrev satPosIn : sat.Relations 2 := .posIn

/-- `negIn c x`: the variable `x` occurs negatively in the clause `c`. -/
abbrev satNegIn : sat.Relations 2 := .negIn

end Lax904597.Sat
end

-- Lax564036.Tautology
section
namespace Lax564036.Tautology

open Lax904597.Problems Lax485149.Problems

open Lax904597.Sat

open FirstOrder

open Language Structure BoundedFormula

section Taut

variable (A : Type) [sat.Structure A]

/-- A CNF instance of the NP core, read as a formula in disjunctive normal form,
is a *tautology* when every assignment of truth values to its elements makes
some term true – that is, satisfies every literal of that term. (Elements that
are not variables of the formula may be assigned arbitrarily; they are harmless
since no term mentions them.) -/
def Tautology : Prop :=
  ∀ ν : A → Prop, ∃ c : A, RelMap satIsClause ![c] ∧
    ∀ x : A, (RelMap satPosIn ![c, x] → ν x) ∧ (RelMap satNegIn ![c, x] → ¬ν x)

end Taut

end Lax564036.Tautology
end

-- Lax799700.Problems
section
namespace Lax799700.Problems
end Lax799700.Problems
end

-- Lax799700.Common
section
namespace Lax799700.Common

open Lax904597.Sat

section Decode

variable {A : Type}

end Decode

open FirstOrder

namespace SatOcc

open Language Structure

variable {A : Type} [sat.Structure A]

/-- `c` is a clause. -/
def IsCl (c : A) : Prop := RelMap satIsClause ![c]

/-- `x` occurs positively in `c`. -/
def PosIn (c x : A) : Prop := RelMap satPosIn ![c, x]

/-- `x` occurs negatively in `c`. -/
def NegIn (c x : A) : Prop := RelMap satNegIn ![c, x]

/-- The literal `(x, s)` occurs in the clause `c` (`s = true` for a positive
occurrence). Occurrences are restricted to actual clauses, so that stray
`posIn`/`negIn` facts on non-clause elements do not create gadgets. -/
def OccIn (c x : A) (s : Bool) : Prop := IsCl c ∧ if s then PosIn c x else NegIn c x

end SatOcc

end Lax799700.Common
end

-- Lax799700.ThreeSat
section
namespace Lax799700.ThreeSat

open Lax799700.Common Lax904597.Sat

open FirstOrder

open Language Structure

section ThreeSat

variable (A : Type) [sat.Structure A]

/-- Every clause of a `Language.sat`-structure has at most three literal
occurrences: among any four occurrences of a clause, two coincide (as signed
occurrences). -/
def WidthAtMostThree : Prop :=
  ∀ (c : A) (x : Fin 4 → A) (s : Fin 4 → Bool),
    (∀ i, SatOcc.OccIn c (x i) (s i)) → ∃ i j, i ≠ j ∧ x i = x j ∧ s i = s j

end ThreeSat

open Lax904597.Problems Lax904597.Classes Lax799700.Problems

end Lax799700.ThreeSat
end

-- Lax564036.ThreeDnfTautology
section
namespace Lax564036.ThreeDnfTautology

open Lax904597.Problems Lax485149.Problems

open Lax799700.ThreeSat Lax564036.Tautology Lax904597.Sat

open FirstOrder

open Language Structure

section Problems

variable (A : Type) [sat.Structure A]

/-- An instance, read as a formula in disjunctive normal form,
is a yes-instance of 3-DNF-TAUT if every term has at most three literal
occurrences and every truth assignment satisfies all the literals of some
term. -/
def ThreeDnfTautology : Prop :=
  WidthAtMostThree A ∧ Tautology A

end Problems

end Lax564036.ThreeDnfTautology
end

-- Lax564036.ThreeDnfTautologyInvariance
section
namespace Lax564036.ThreeDnfTautologyInvariance

open FirstOrder FirstOrder.Language

open Lax904597.Problems Lax904597.Interpretations Lax904597.Relativized Lax904597.SecondOrder

open Lax904597.Classes Lax904597.Sat Lax904597.Machines

open Lax485149.Problems Lax485149.Complement Lax535992.ClassPTIME

open Lax564036.Hierarchy Lax564036.Difference Lax564036.Tautology Lax564036.ThreeDnfTautology

open Lax564036.SatUnsat Lax564036.QuantifiedBooleanFormulas Lax564036.AlternatingMachines

/-- Being a tautology of width at most three is isomorphism-invariant. -/
axiom threeDnfTautology_iso : ∀ {A B : Type} [sat.Structure A] [sat.Structure B],
  (A ≃[sat] B) → (ThreeDnfTautology A ↔ ThreeDnfTautology B)

end Lax564036.ThreeDnfTautologyInvariance
end
