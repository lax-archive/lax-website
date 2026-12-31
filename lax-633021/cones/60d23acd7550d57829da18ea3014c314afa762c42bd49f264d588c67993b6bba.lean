-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.Field.ZMod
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
import Mathlib.Data.ZMod.Basic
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

def WidthAtMost (k : ℕ) (F : Formula) : Prop :=
  ∀ clause ∈ F.clauses, clause.length ≤ k

end Lax489179.Satisfiability
end

-- Lax633021.WeakETH
section
namespace Lax633021.WeakETH

open Lax489179.Satisfiability Lax489179.TuringMachine

def size (F : Formula) : ℕ := F.numVars + F.clauses.length

end Lax633021.WeakETH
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

-- Lax633021.ClauseTriangles
section
namespace Lax633021.ClauseTriangles

open Lax489179.Satisfiability Lax956329.Instances PowerClasses

open scoped Classical

abbrev Row (P : Formula) := Fin P.clauses.length

abbrev NonemptyRows (P : Formula) := ∀ i : Row P, P.clauses.get i ≠ []

end Lax633021.ClauseTriangles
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
end Lax633021.TensorTest
end

-- Lax633021.GridGap
section
namespace Lax633021.GridGap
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

-- Lax633021.PointChecks
section
namespace Lax633021.PointChecks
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

-- Lax633021.GridProgram
section
namespace Lax633021.GridProgram

open Lax489179.Satisfiability ClauseTriangles ClauseLayout FormulaGrid GridSwitch

open TensorTest GridScale WeakETH BitComputations

structure Frame where
  P : Formula
  width : WidthAtMost 3 P
  rows : NonemptyRows P
  d : ℕ
  q : ℕ
  scale : Scale (size P) d q

end Lax633021.GridProgram
end

-- Lax633021.DenseBlocks
section
namespace Lax633021.DenseBlocks

open Lax489179.Satisfiability BitComputations BooleanBlocks

def expense (U M : ℕ) := 2^(((U+M)*2)*((M+1)*3)+U+M)

open scoped Classical

end Lax633021.DenseBlocks
end

-- Lax633021.GridTranslation
section
namespace Lax633021.GridTranslation

open GridProgram GridCNF DenseBlocks LocalBlocks BitComputations WeakETH Lax489179.Satisfiability

def inputs (d q : ℕ) := labels d * ((1+d*q)*q)

def overhead (d q : ℕ) := expense (inputs d q) (blockSize d q q)

def budget (t : Frame) := size t.P + t.q^t.d + overhead t.d t.q

end Lax633021.GridTranslation
end
