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
end Lax633021.ClauseTriangles
end

-- Lax633021.GapTest
section
namespace Lax633021.GapTest
end Lax633021.GapTest
end

-- Lax633021.GridCNF
section
namespace Lax633021.GridCNF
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

-- Lax633021.ChooseScale
section
namespace Lax633021.ChooseScale

open Lax489179.Satisfiability SATParser PowerPlan WeakETH GridScale BitComputations

axiom choose :
    ∃ d q : Input → ℕ, (∀ p, Scale (size p.val) (d p) (q p)) ∧
      Fast (fun p : Input => size p.val) (fun p => encode p.val)
        (fun p => encodeNat (d p) ++ (encodeNat (q p) ++ encode (source p)))

end Lax633021.ChooseScale
end
