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

-- Lax799700.SetFamily
section
namespace Lax799700.SetFamily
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

open FirstOrder

open FirstOrder.Language

/-- The relation symbols of the language. -/
inductive bipGraphRel : ℕ → Type where
/-- `left a`: the vertex `a` is on the left side. -/
  | left : bipGraphRel 1
/-- `edge a b`: there is an edge between `a` and `b`; read for `a` on the
  left and `b` on the right. -/
  | edge : bipGraphRel 2
  deriving DecidableEq

/-- The relational language of bipartite graphs given with their bipartition. -/
def bipGraph : FirstOrder.Language :=
  ⟨fun _ => Empty, bipGraphRel⟩

/-- `left a`: the vertex `a` is on the left side. -/
abbrev bgLeft : bipGraph.Relations 1 :=
  .left

/-- `edge a b`: there is an edge between `a` and `b`; read for `a` on the
  left and `b` on the right. -/
abbrev bgEdge : bipGraph.Relations 2 :=
  .edge

open FirstOrder

open Language Structure

section Shorthands

variable {A : Type} [bipGraph.Structure A]

/-- `left a`: the vertex `a` is on the left side.  -/
def BGLeft {A : Type} [bipGraph.Structure A] (a0 : A) : Prop :=
  FirstOrder.Language.Structure.RelMap bgLeft ![a0]

/-- `edge a b`: there is an edge between `a` and `b`; read for `a` on the
left and `b` on the right.  -/
def BGEdge {A : Type} [bipGraph.Structure A] (a0 : A) (a1 : A) : Prop :=
  FirstOrder.Language.Structure.RelMap bgEdge ![a0, a1]

end Shorthands

/-- The set `S` of true variables satisfies the partitioned positive 2-DNF
formula of a bipartite graph – one variable per vertex, one term `x ∧ y` per
edge from a left vertex `x` to a right vertex `y`: some term has both its
variables true. -/
def Pp2dnfModel (A : Type) [bipGraph.Structure A] (S : A → Prop) : Prop :=
  ∃ x y : A, S x ∧ S y ∧ BGLeft x ∧ ¬BGLeft y ∧ BGEdge x y

open Lax366625.CountingProblems

end Lax859101.CountingBipartite
end

-- Lax859101.CountingDnf
section
namespace Lax859101.CountingDnf
end Lax859101.CountingDnf
end

-- Lax859101.CountingNaeSat
section
namespace Lax859101.CountingNaeSat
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

-- Lax859101.BipartiteValues
section
namespace Lax859101.BipartiteValues

open FirstOrder FirstOrder.Language FirstOrder.Language.Structure

open Lax904597.Problems Lax904597.Sat Lax799700.SetFamily

open Lax366625.CountingProblems Lax366625.CountingClasses Lax366625.WitnessCounting
    Lax366625.CountingSat

open Lax859101.OneCallReductions Lax859101.SubtractiveReductions Lax859101.CountingDnf
    Lax859101.CountingNaeSat Lax859101.CountingRestrictedSat Lax859101.CountingAllSets
        Lax859101.CountingBipartite

/-- The number counted by #PP2DNF is isomorphism-invariant. -/
axiom sharpPP2DNF_count_iso :
  ∀ {A B : Type} [Lax859101.CountingBipartite.bipGraph.Structure A]
      [Lax859101.CountingBipartite.bipGraph.Structure B],
    (A ≃[Lax859101.CountingBipartite.bipGraph] B) → Nat.card
        {S : A → Prop // Pp2dnfModel A S} = Nat.card {S : B → Prop // Pp2dnfModel B S}

end Lax859101.BipartiteValues
end
