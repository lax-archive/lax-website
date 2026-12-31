-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Data.Fin.Basic
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Int.Basic
import Mathlib.Data.List.Basic
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Nat.Bitwise
import Mathlib.Data.Set.Basic
import Mathlib.SetTheory.Cardinal.Finite
import Mathlib.Tactic.DeriveFintype

-- Lax808846.Ram
section
namespace Lax808846.Ram
end Lax808846.Ram
end

-- Lax489179.Satisfiability
section
namespace Lax489179.Satisfiability

def encodeNat (n : ℕ) : List Bool := List.replicate n true ++ [false]

end Lax489179.Satisfiability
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

-- Lax633021.RamHistory
section
namespace Lax633021.RamHistory

open Lax808846.Ram Lax489179.Satisfiability StackMachine BitComputations BinaryArithmetic

def stream (w : ℕ) (xs : List ℕ) := xs.flatMap (bits w)

def packet (w : ℕ) (xs : List ℕ) :=
  encodeNat w ++ (encodeNat xs.length ++ stream w xs)

end Lax633021.RamHistory
end
