-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Data.Fin.Basic
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Int.Basic
import Mathlib.Data.List.Basic
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Nat.Bitwise
import Mathlib.Data.Nat.Size
import Mathlib.Data.Set.Basic
import Mathlib.SetTheory.Cardinal.Finite
import Mathlib.Tactic.DeriveFintype

-- Lax213208.Programs
section
namespace Lax213208.Programs
end Lax213208.Programs
end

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

-- Lax633021.BinaryArithmetic
section
namespace Lax633021.BinaryArithmetic

open StackMachine BitComputations

def bits (w x : ℕ) : Word := List.ofFn fun i : Fin w => x.testBit i.val

end Lax633021.BinaryArithmetic
end

-- Lax489179.Satisfiability
section
namespace Lax489179.Satisfiability

def encodeNat (n : ℕ) : List Bool := List.replicate n true ++ [false]

end Lax489179.Satisfiability
end

-- Lax633021.StackTransfer
section
namespace Lax633021.StackTransfer

open StackMachine BinaryArithmetic Lax489179.Satisfiability Lax213208.Programs

def raw : List ℕ → Word
  | [] => []
  | x :: xs => (bits x.size x).reverse.flatMap (fun b => [true,b]) ++ false :: raw xs

def packet (k : ℕ) (xs : List ℕ) :=
  encodeNat k ++ (encodeNat xs.length ++ raw xs.reverse)

end Lax633021.StackTransfer
end
