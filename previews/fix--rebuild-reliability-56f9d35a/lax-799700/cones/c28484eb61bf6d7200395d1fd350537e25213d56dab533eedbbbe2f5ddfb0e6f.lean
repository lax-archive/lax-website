-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Finprod
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Set.Card
import Mathlib.Data.Set.Finite.Lemmas
import Mathlib.Logic.Equiv.Prod
import Mathlib.ModelTheory.Complexity
import Mathlib.ModelTheory.Order
import Mathlib.ModelTheory.Semantics
import Mathlib.ModelTheory.Syntax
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

-- Lax904597.Machines
section
namespace Lax904597.Machines
end Lax904597.Machines
end

-- Lax799700.Hamilton
section
namespace Lax799700.Hamilton

open Lax904597.Machines

open FirstOrder

open FirstOrder.Language

/-- The relation symbols of the language. -/
inductive digraphRel : ℕ → Type where
/-- `arc a b`: there is an arc from `a` to `b`. -/
  | arc : digraphRel 2
  deriving DecidableEq

/-- The relational language of digraphs: one binary relation. The undirected
problem reads it symmetrically rather than on a vocabulary of its own. -/
def digraph : FirstOrder.Language :=
  ⟨fun _ => Empty, digraphRel⟩

/-- `arc a b`: there is an arc from `a` to `b`. -/
abbrev dgArc : digraph.Relations 2 :=
  .arc

open FirstOrder

open Language Structure

section Tour

variable {A : Type}

end Tour

section Problems

variable {A : Type} [digraph.Structure A]

/-- `arc a b`: there is an arc from `a` to `b`.  -/
def DGArc {A : Type} [digraph.Structure A] (a0 : A) (a1 : A) : Prop :=
  FirstOrder.Language.Structure.RelMap dgArc ![a0, a1]

/-- There is an edge between `a` and `b`: the arc relation read
symmetrically, which is how the undirected problem reads its instance. -/
def DGEdge (a b : A) : Prop := DGArc a b ∨ DGArc b a

end Problems

open Lax904597.Problems Lax904597.Classes Lax799700.Problems

end Lax799700.Hamilton
end
