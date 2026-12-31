-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Group.Defs
import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Maps
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Fin.Basic
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Int.Basic
import Mathlib.Data.List.Basic
import Mathlib.Data.List.OfFn
import Mathlib.Data.NNReal.Basic
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Nat.Bitwise
import Mathlib.Data.Nat.Factorial.Basic
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Nat.Log
import Mathlib.Data.Nat.Pairing
import Mathlib.Data.Rat.Floor
import Mathlib.Data.Real.Archimedean
import Mathlib.Data.Set.Basic
import Mathlib.Data.Set.Card
import Mathlib.LinearAlgebra.Lagrange
import Mathlib.Logic.Equiv.Defs
import Mathlib.Logic.Equiv.Fin.Basic
import Mathlib.SetTheory.Cardinal.Finite
import Mathlib.Tactic.DeriveFintype

-- Lax489179.TuringMachine
section
namespace Lax489179.TuringMachine
end Lax489179.TuringMachine
end

-- Lax633021.StackMachine
section
namespace Lax633021.StackMachine

open Lax489179.TuringMachine

inductive Op (Q A : Type)
  | jump (q : Q)
  | push (i : ℕ) (b : Bool) (q : Q)
  | pop (i : ℕ) (k : Option Bool → Q)
  | ret (a : A)

structure Code (A : Type) where
  Q : Type
  [finite : Fintype Q]
  start : Q
  instr : Q → Op Q A

attribute [instance] Code.finite

variable {A : Type}

end Lax633021.StackMachine
end

-- Lax633021.BitComputations
section
namespace Lax633021.BitComputations
end Lax633021.BitComputations
end

-- Lax489179.Satisfiability
section
namespace Lax489179.Satisfiability

abbrev Literal (n : ℕ) := Fin n × Bool

abbrev Clause (n : ℕ) := List (Literal n)

structure Formula where
  numVars : ℕ
  clauses : List (Clause numVars)

def Satisfiable (F : Formula) : Prop :=
  ∃ assignment : Fin F.numVars → Bool,
    ∀ clause ∈ F.clauses, ∃ literal ∈ clause, assignment literal.1 = literal.2

def WidthAtMost (k : ℕ) (F : Formula) : Prop :=
  ∀ clause ∈ F.clauses, clause.length ≤ k

def encodeNat (n : ℕ) : List Bool := List.replicate n true ++ [false]

def encodeLiteral {n : ℕ} (literal : Literal n) : List Bool :=
  encodeNat literal.1.val ++ [literal.2]

def encodeClause {n : ℕ} (clause : Clause n) : List Bool :=
  encodeNat clause.length ++ clause.flatMap encodeLiteral

def encode (F : Formula) : List Bool :=
  encodeNat F.numVars ++ encodeNat F.clauses.length ++ F.clauses.flatMap encodeClause

end Lax489179.Satisfiability
end

-- Lax633021.WeakETH
section
namespace Lax633021.WeakETH

open Lax489179.Satisfiability Lax489179.TuringMachine

def size (F : Formula) : ℕ := F.numVars + F.clauses.length

end Lax633021.WeakETH
end

-- Lax633021.SATParser
section
namespace Lax633021.SATParser

open Lax489179.Satisfiability WeakETH BitComputations

abbrev Input := {P : Formula // WidthAtMost 3 P}

def empty (P : Formula) := P.clauses.any List.isEmpty

end Lax633021.SATParser
end

-- Lax956329.Instances
section
namespace Lax956329.Instances
end Lax956329.Instances
end

-- Lax633021.PowerClasses
section
namespace Lax633021.PowerClasses
end Lax633021.PowerClasses
end

-- Lax633021.WeightedIndependentSet
section
namespace Lax633021.WeightedIndependentSet
end Lax633021.WeightedIndependentSet
end

-- Lax633021.MISReduction
section
namespace Lax633021.MISReduction
end Lax633021.MISReduction
end

-- Lax633021.ClauseTriangles
section
namespace Lax633021.ClauseTriangles

open Lax489179.Satisfiability Lax956329.Instances PowerClasses

open scoped Classical

abbrev Row (P : Formula) := Fin P.clauses.length

abbrev NonemptyRows (P : Formula) := ∀ i : Row P, P.clauses.get i ≠ []

noncomputable def occurrences (P : Formula) (x : Fin P.numVars) : Finset (Row P) :=
  Finset.univ.filter fun i => ∃ l ∈ P.clauses.get i, l.1 = x

noncomputable def satisfied (P : Formula) (a : Fin P.numVars → Bool) : Finset (Row P) :=
  Finset.univ.filter fun i => ∃ l ∈ P.clauses.get i, a l.1 = l.2

end Lax633021.ClauseTriangles
end

-- Lax633021.GapTest
section
namespace Lax633021.GapTest
end Lax633021.GapTest
end

-- Lax633021.BooleanBlocks
section
namespace Lax633021.BooleanBlocks

variable {U K : Type}

def cost (q : ℕ) := (q+1)^3

end Lax633021.BooleanBlocks
end

-- Lax633021.ClauseLayout
section
namespace Lax633021.ClauseLayout
end Lax633021.ClauseLayout
end

-- Lax633021.TensorTest
section
namespace Lax633021.TensorTest

open Polynomial

open scoped Classical

variable {X K : Type} [Field K] {d : ℕ}

variable [Fintype X]

def loss (d : ℕ) := 2 ^ (3 * d * d)

end Lax633021.TensorTest
end

-- Lax633021.GridIdentities
section
namespace Lax633021.GridIdentities
end Lax633021.GridIdentities
end

-- Lax633021.GridGap
section
namespace Lax633021.GridGap

open TensorTest GridIdentities

open scoped Classical

variable {X K I J : Type} [Field K] {d : ℕ}

variable [Fintype X]

variable [Fintype I] [Fintype J]

def factor (q d L : ℕ) := 2^d*((L+d+q)*loss d+1)

end Lax633021.GridGap
end

-- Lax633021.GridSwitch
section
namespace Lax633021.GridSwitch
end Lax633021.GridSwitch
end

-- Lax633021.FormulaGrid
section
namespace Lax633021.FormulaGrid
end Lax633021.FormulaGrid
end

-- Lax633021.LineChecks
section
namespace Lax633021.LineChecks
end Lax633021.LineChecks
end

-- Lax633021.PointChecks
section
namespace Lax633021.PointChecks

open LineChecks FormulaGrid GridGap GridSwitch TensorTest ClauseLayout

open ClauseTriangles Lax489179.Satisfiability

variable {X K I J : Type} [Field K] {d : ℕ}

def charge (q d m t : ℕ) :=
  let area := 3^d*q^2
  m*area + t*(d*area+1+d*q)

def loss (q d : ℕ) :=
  factor q d (3+q^2) * charge q d (1+3*(2*d+1)) (6+3*(2*d))

end Lax633021.PointChecks
end

-- Lax633021.LocalBlocks
section
namespace Lax633021.LocalBlocks

open TensorTest GridGap GridSwitch FormulaGrid PointChecks BooleanBlocks

open scoped Classical

variable {X K : Type} {d : ℕ}

variable [Field K] [Fintype K]

def addends (s b : ℕ) := 1+s*(b+1)

def readSize (k : ℕ) := addends k 1

def compareSize (k a b : ℕ) := cost k*(a+b+1)+1

def lineSize (d q k : ℕ) :=
  d*(q*compareSize k (readSize k) (addends q (readSize k+2)))

def equationSize (q k : ℕ) :=
  5*readSize k + 10 + addends q (readSize k+2)

def blockSize (d q k : ℕ) :=
  (1+3*(2*d+1))*lineSize d q k + (6+3*(2*d))*
    (d*lineSize d q k +
      (compareSize k (equationSize q k) (addends d (readSize k)) +
        d*(q*compareSize k (readSize k) 1)))

end Lax633021.LocalBlocks
end

-- Lax633021.GridCNF
section
namespace Lax633021.GridCNF

open LocalBlocks ClauseTriangles Lax489179.Satisfiability

def labels (d : ℕ) := (1+3*(2*d+1))+(6+3*(2*d))*d

def rows (d q k : ℕ) := blockSize d q k+1

def degree (d q k : ℕ) := (1+d*q)*rows d q k

def inverse (d q k : ℕ) := rows d q k * PointChecks.loss q d

def Result (P Q : Formula) (d q k : ℕ) :=
  WidthAtMost 3 Q ∧ NonemptyRows Q ∧ 0 < Q.clauses.length ∧
  Q.numVars ≤ q^d * (labels d*k+blockSize d q k) ∧
  q^d ≤ Q.clauses.length ∧ Q.clauses.length ≤ q^d * rows d q k ∧
  (∀ v, (occurrences Q v).card ≤ degree d q k) ∧
  (Satisfiable P → Satisfiable Q) ∧
  (¬ Satisfiable P → ∀ a, Q.clauses.length ≤
    inverse d q k * (Q.clauses.length - (satisfied Q a).card))

end Lax633021.GridCNF
end

-- Lax633021.GridScale
section
namespace Lax633021.GridScale

open Lax489179.Satisfiability WeakETH GridCNF ClauseTriangles

def side (d : ℕ) := 4*2^(d^2)

def Scale (s d q : ℕ) :=
  0 < d ∧ 2^((d-1)^3) ≤ s+1 ∧ s+1 ≤ 2^(d^3) ∧
    q.Prime ∧ 4*side d < q ∧ q ≤ 8*side d

end Lax633021.GridScale
end

-- Lax633021.WeakGap
section
namespace Lax633021.WeakGap
end Lax633021.WeakGap
end

-- Lax633021.PowerPlan
section
namespace Lax633021.PowerPlan

open Lax489179.Satisfiability Lax633021.WeightedIndependentSet

open ClauseTriangles GridCNF GridScale WeakETH WeakGap GapTest MISReduction PowerClasses

open SATParser BitComputations

def source (p : Input) : Formula :=
  if empty p.val then ⟨size p.val,[]⟩ else p.val

variable {a : ℚ} {R : ℕ}

end Lax633021.PowerPlan
end

-- Lax633021.PowerBuilder
section
namespace Lax633021.PowerBuilder

open Lax489179.Satisfiability ClauseTriangles GridScale GridCNF WeakETH

open WeakGap PowerClasses SATParser PowerPlan BitComputations

structure Seed (p : Input) where
  d : ℕ
  q : ℕ
  scale : Scale (size p.val) d q
  Q : Formula
  result : Result (source p) Q d q q

variable {p : Input}

def packet (s : Seed p) := encodeNat s.d ++ (encodeNat s.q ++ encode s.Q)

end Lax633021.PowerBuilder
end
