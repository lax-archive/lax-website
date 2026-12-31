-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Int.Basic
import Mathlib.Data.List.Basic
import Mathlib.Data.Nat.Bitwise
import Mathlib.SetTheory.Cardinal.Finite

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

structure Args where
  w : ℕ
  x : ℕ
  y : ℕ
  hx : x < 2^w
  hy : y < 2^w

def packet (a : Args) : Word :=
  List.replicate a.w true ++ [false] ++ bits a.w a.x ++ bits a.w a.y

end Lax633021.BinaryArithmetic
end
