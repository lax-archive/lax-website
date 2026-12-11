-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Finprod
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

-- Lax799700.JobSequencing
section
namespace Lax799700.JobSequencing

open Lax799700.Common Lax904597.Machines

open FirstOrder

open FirstOrder.Language

/-- The relation symbols of the language. -/
inductive jobSeqRel : ℕ → Type where
/-- `job j`: `j` is a job. -/
  | job : jobSeqRel 1
/-- `posn p`: `p` is a bit position. -/
  | posn : jobSeqRel 1
/-- `time j p`: the execution time of `j` has bit 1 at position `p`. -/
  | time : jobSeqRel 2
/-- `dline j p`: the deadline of `j` has bit 1 at position `p`. -/
  | dline : jobSeqRel 2
/-- `pen j p`: the penalty of `j` has bit 1 at position `p`. -/
  | pen : jobSeqRel 2
/-- `bnd p`: the penalty bound has bit 1 at position `p`. -/
  | bnd : jobSeqRel 1
/-- `le a b`: the linear order carrying the place values. -/
  | le : jobSeqRel 2
  deriving DecidableEq

/-- The relational language of job-sequencing instances: jobs and bit
positions, the bits of each job's execution time, deadline and penalty, the
bits of the penalty bound, and a linear order. -/
def jobSeq : FirstOrder.Language :=
  ⟨fun _ => Empty, jobSeqRel⟩

/-- `time j p`: the execution time of `j` has bit 1 at position `p`. -/
abbrev jsTime : jobSeq.Relations 2 :=
  .time

open FirstOrder

open Language Structure

section Shorthands

variable {A : Type} [jobSeq.Structure A]

/-- `time j p`: the execution time of `j` has bit 1 at position `p`.  -/
def JSTime {A : Type} [jobSeq.Structure A] (a0 : A) (a1 : A) : Prop :=
  FirstOrder.Language.Structure.RelMap jsTime ![a0, a1]

end Shorthands

section Schedule

variable {A : Type} [jobSeq.Structure A]

end Schedule

section Problem

variable (A : Type) [jobSeq.Structure A]

end Problem

open Lax904597.Problems Lax904597.Classes Lax799700.Problems

end Lax799700.JobSequencing
end
