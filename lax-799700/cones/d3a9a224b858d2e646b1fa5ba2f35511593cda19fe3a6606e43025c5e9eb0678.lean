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

-- Lax799700.ZeroOneIP
section
namespace Lax799700.ZeroOneIP

open Lax799700.Common Lax904597.Machines

open FirstOrder

open FirstOrder.Language

/-- The relation symbols of the language. -/
inductive zeroOneIPRel : ℕ → Type where
/-- `col j`: `j` is a column, that is, a `0-1` variable. -/
  | col : zeroOneIPRel 1
/-- `row r`: `r` is a row, that is, an equation. -/
  | row : zeroOneIPRel 1
/-- `posn p`: `p` is a bit position. -/
  | posn : zeroOneIPRel 1
/-- `coef r j p`: the entry of row `r` in column `j` has bit 1 at `p`. -/
  | coef : zeroOneIPRel 3
/-- `rhs r p`: the right-hand side of row `r` has bit 1 at `p`. -/
  | rhs : zeroOneIPRel 2
/-- `le a b`: the linear order carrying the place values. -/
  | le : zeroOneIPRel 2
  deriving DecidableEq

/-- The relational language of 0-1 integer programs: columns, rows and bit
positions, the bits of each entry and of each right-hand side, and a linear
order. -/
def zeroOneIP : FirstOrder.Language :=
  ⟨fun _ => Empty, zeroOneIPRel⟩

/-- `coef r j p`: the entry of row `r` in column `j` has bit 1 at `p`. -/
abbrev ipCoef : zeroOneIP.Relations 3 :=
  .coef

open FirstOrder

open Language Structure

section Shorthands

variable {A : Type} [zeroOneIP.Structure A]

/-- `coef r j p`: the entry of row `r` in column `j` has bit 1 at `p`.  -/
def IPCoef {A : Type} [zeroOneIP.Structure A] (a0 : A) (a1 : A) (a2 : A) : Prop :=
  FirstOrder.Language.Structure.RelMap ipCoef ![a0, a1, a2]

end Shorthands

section Problem

variable (A : Type) [zeroOneIP.Structure A]

end Problem

open Lax904597.Problems Lax904597.Classes Lax799700.Problems

end Lax799700.ZeroOneIP
end
