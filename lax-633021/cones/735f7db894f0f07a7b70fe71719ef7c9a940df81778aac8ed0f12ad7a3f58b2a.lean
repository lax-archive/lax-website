-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Data.Fin.Basic
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Int.Basic
import Mathlib.Data.List.Basic
import Mathlib.Logic.Equiv.Fin.Basic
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

-- Lax489179.Satisfiability
section
namespace Lax489179.Satisfiability

def encodeNat (n : ℕ) : List Bool := List.replicate n true ++ [false]

end Lax489179.Satisfiability
end

-- Lax633021.BinaryRouting
section
namespace Lax633021.BinaryRouting

open Lax489179.Satisfiability StackMachine BitComputations Equiv

def matrix {n m : ℕ} (t : Fin n → Fin m) : Word :=
  List.ofFn fun i : Fin (n*m) =>
    let p := finProdFinEquiv.symm i
    decide (t p.1 = p.2)

structure Task where
  n : ℕ
  b : ℕ
  size : n = 2^b
  π : Perm (Fin n)

structure Query where
  t : Task
  k : ℕ
  le : k ≤ t.b

def packet (z : Query) :=
  encodeNat z.t.n ++ (encodeNat z.t.b ++ (encodeNat z.k ++ matrix z.t.π))

end Lax633021.BinaryRouting
end
