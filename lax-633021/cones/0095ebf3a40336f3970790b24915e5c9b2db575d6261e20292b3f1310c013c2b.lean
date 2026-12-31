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

abbrev Word := List Bool

abbrev Store := ℕ → Word

def input (x : Word) : Store := fun i => if i = 0 then x else []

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

def Op.exec {Q : Type} (s : Store) : Op Q A → A ⊕ (Q × Store)
  | .jump q => .inr (q,s)
  | .push i b q => .inr (q,Function.update s i (b :: s i))
  | .pop i k => .inr (k (s i).head?,Function.update s i (s i).tail)
  | .ret a => .inl a

inductive Run (P : Code A) : P.Q → Store → A → Store → ℕ → Prop
  | done {q s a} (e : (P.instr q).exec s = .inl a) : Run P q s a s 1
  | next {q s r u a z t} (e : (P.instr q).exec s = .inr (r,u))
      (h : Run P r u a z t) : Run P q s a z (t+1)

def Computes (P : Code A) (s : Store) (a : A) (z : Store) (t : ℕ) :=
  ∃ k ≤ t, Run P P.start s a z k

end Lax633021.StackMachine
end

-- Lax633021.BitComputations
section
namespace Lax633021.BitComputations

open StackMachine Lax489179.TuringMachine

variable {I : Type}

def Poly (B f : I → ℕ) := ∃ c : ℕ, ∀ i, f i ≤ (B i+2)^c

def Fast (B : I → ℕ) (x y : I → Word) :=
  Poly B (fun i => (x i).length) ∧
    ∃ (P : Code Unit) (c : ℕ), ∀ i, Computes P (input (x i)) () (input (y i)) ((B i+2)^c)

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

noncomputable def occurrences (P : Formula) (x : Fin P.numVars) : Finset (Row P) :=
  Finset.univ.filter fun i => ∃ l ∈ P.clauses.get i, l.1 = x

noncomputable def satisfied (P : Formula) (a : Fin P.numVars → Bool) : Finset (Row P) :=
  Finset.univ.filter fun i => ∃ l ∈ P.clauses.get i, a l.1 = l.2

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

def packet (t : Frame) := encodeNat t.d ++ (encodeNat t.q ++ encode t.P)

axiom generate : ∃ Q : Frame → Formula,
    (∀ t, Result t.P (Q t) t.d t.q t.q) ∧ Fast budget packet (fun t => encode (Q t))

end Lax633021.GridTranslation
end
