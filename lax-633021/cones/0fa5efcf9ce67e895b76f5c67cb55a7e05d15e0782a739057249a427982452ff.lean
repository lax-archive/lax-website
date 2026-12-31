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

end Lax489179.Satisfiability
end

-- Lax633021.BooleanBlocks
section
namespace Lax633021.BooleanBlocks
end Lax633021.BooleanBlocks
end

-- Lax633021.DenseBlocks
section
namespace Lax633021.DenseBlocks

open Lax489179.Satisfiability BitComputations BooleanBlocks

def count (U M : ℕ) := ((U+M)*2)^((M+1)*3)

abbrev BlockNo (U M : ℕ) := Fin (count U M)

def sign (a : Fin 2) := decide (a.val = 1)

def lit {U M : ℕ} (b : BlockNo U M) (i : Fin (M+1)) (j : Fin 3) :
    Literal (U+M) :=
  let a := (finFunctionFinEquiv (m := (U+M)*2) (n := (M+1)*3)).symm b (finProdFinEquiv (i,j))
  let p := (finProdFinEquiv (m := U+M) (n := 2)).symm a
  (p.1, sign p.2)

def join {U M : ℕ} (x : Fin U → Bool) (y : Fin M → Bool) :=
  Sum.elim x y ∘ finSumFinEquiv.symm

def Pass {U M : ℕ} (b : BlockNo U M) (w : Fin (U+M) → Bool) :=
  ∀ i, ∃ j, w (lit b i j).1 = (lit b i j).2

def Represents {U M : ℕ} (b : BlockNo U M) (P : (Fin U → Bool) → Prop) :=
  ∀ x, P x ↔ ∃ y : Fin M → Bool, Pass b (join x y)

open scoped Classical

end Lax633021.DenseBlocks
end
