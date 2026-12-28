-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Coloring.Vertex
import Mathlib.Data.Finite.Sigma
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Lattice
import Mathlib.Data.Prod.Lex
import Mathlib.Data.Set.Finite.Lemmas
import Mathlib.Logic.Equiv.Fin.Basic
import Mathlib.ModelTheory.Complexity
import Mathlib.ModelTheory.Graph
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

-- Lax420092.Evaluation
section
namespace Lax420092.Evaluation
end Lax420092.Evaluation
end

-- Lax420092.QueryPairs
section
namespace Lax420092.QueryPairs

open Lax420092.Evaluation

open FirstOrder

open FirstOrder.Language

/-- The relation symbols of the language. -/
inductive queryPairRel : ℕ → Type where
/-- `leftVar x`: the element `x` is a variable of the left query. -/
  | leftVar : queryPairRel 1
/-- `rightVar x`: the element `x` is a variable of the right query. -/
  | rightVar : queryPairRel 1
/-- `leftAtom x y`: the left query contains the atom `E(x, y)`. -/
  | leftAtom : queryPairRel 2
/-- `rightAtom x y`: the right query contains the atom `E(x, y)`. -/
  | rightAtom : queryPairRel 2
  deriving DecidableEq

/-- The relational language of pairs of conjunctive queries over a shared
universe of variables and constants. -/
def queryPair : FirstOrder.Language :=
  ⟨fun _ => Empty, queryPairRel⟩

/-- `leftVar x`: the element `x` is a variable of the left query. -/
abbrev qpLeftVar : queryPair.Relations 1 :=
  .leftVar

/-- `rightVar x`: the element `x` is a variable of the right query. -/
abbrev qpRightVar : queryPair.Relations 1 :=
  .rightVar

open FirstOrder

open Language Structure BoundedFormula

section PairShorthands

variable {A : Type} [queryPair.Structure A]

/-- `x` is a variable of the left query. -/
def LVar (x : A) : Prop := RelMap qpLeftVar ![x]

/-- `x` is a variable of the right query. -/
def RVar (x : A) : Prop := RelMap qpRightVar ![x]

/-- `x` is a variable of either query; the non-`PairVar` elements are the
shared constants, whose denotation every database fixes. -/
def PairVar (x : A) : Prop := LVar x ∨ RVar x

end PairShorthands

open Lax904597.Problems Lax799700.Problems

end Lax420092.QueryPairs
end
