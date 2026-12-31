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
end Lax489179.Satisfiability
end

-- Lax633021.BinaryRouting
section
namespace Lax633021.BinaryRouting

open Lax489179.Satisfiability StackMachine BitComputations Equiv

abbrev Pair (n : ℕ) := Perm (Fin n) × Perm (Fin n)

structure Task where
  n : ℕ
  b : ℕ
  size : n = 2^b
  π : Perm (Fin n)

def Move {n : ℕ} (j : ℕ) (p q : Perm (Fin n)) :=
  ∀ x : Fin n, ∀ i : ℕ, j ≠ i → (p.symm (q x)).val.testBit i = x.val.testBit i

def Valid (t : Task) (s : ℕ → Pair t.n) :=
  s 0 = (1,t.π) ∧ (s t.b).1 = (s t.b).2 ∧ ∀ j < t.b,
    Move j (s j).1 (s (j+1)).1 ∧ Move j (s j).2 (s (j+1)).2

end Lax633021.BinaryRouting
end
