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

def encodeNat (n : ℕ) : List Bool := List.replicate n true ++ [false]

end Lax489179.Satisfiability
end

-- Lax633021.BooleanBlocks
section
namespace Lax633021.BooleanBlocks

variable {U K : Type}

abbrev Block (V : Type) := List (List (V × Bool))

def Valid (B : Block U) := ∀ c ∈ B, 0 < c.length ∧ c.length ≤ 3

def Holds (B : Block U) (x : U → Bool) :=
  ∀ c ∈ B, ∃ l ∈ c, x l.1 = l.2

def Certified (M : ℕ) (P : (U → Bool) → Prop) :=
  ∃ (A : Type) (_ : Fintype A) (B : Block (U ⊕ A)),
    Fintype.card A ≤ M ∧ B.length ≤ M ∧ Valid B ∧
      ∀ x, P x ↔ ∃ y, Holds B (Sum.elim x y)

end Lax633021.BooleanBlocks
end

-- Lax633021.DenseBlocks
section
namespace Lax633021.DenseBlocks

open Lax489179.Satisfiability BitComputations BooleanBlocks

def sign (a : Fin 2) := decide (a.val = 1)

def answer {n : ℕ} (x : Fin (2^n)) (j : Fin n) :=
  sign (finFunctionFinEquiv.symm x j)

structure Local where
  U : ℕ
  M : ℕ
  pos : 0 < U
  P : (Fin U → Bool) → Prop
  ok : Certified M P

open scoped Classical

noncomputable def packet (l : Local) :=
  encodeNat l.U ++ (encodeNat l.M ++
    List.ofFn (fun i : Fin (2^l.U) => decide (l.P (answer i))))

end Lax633021.DenseBlocks
end
