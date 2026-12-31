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

abbrev Pair (n : ℕ) := Perm (Fin n) × Perm (Fin n)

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

def emit {n : ℕ} (s : Pair n) := matrix s.1 ++ matrix s.2

def Move {n : ℕ} (j : ℕ) (p q : Perm (Fin n)) :=
  ∀ x : Fin n, ∀ i : ℕ, j ≠ i → (p.symm (q x)).val.testBit i = x.val.testBit i

def Valid (t : Task) (s : ℕ → Pair t.n) :=
  s 0 = (1,t.π) ∧ (s t.b).1 = (s t.b).2 ∧ ∀ j < t.b,
    Move j (s j).1 (s (j+1)).1 ∧ Move j (s j).2 (s (j+1)).2

axiom solve :
    ∃ s : ∀ t : Task, ℕ → Pair t.n, (∀ t, Valid t (s t)) ∧
      Fast (fun z : Query => z.t.n) packet (fun z => emit (s z.t z.k))

end Lax633021.BinaryRouting
end
