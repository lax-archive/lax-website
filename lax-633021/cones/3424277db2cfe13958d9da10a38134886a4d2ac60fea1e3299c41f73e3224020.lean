-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Int.Basic
import Mathlib.Data.List.Basic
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

abbrev Rounds (n : I → ℕ) := Σ i, Fin (n i+1)

def flag (n j : ℕ) := decide (j < n)

axiom loop (B n : I → ℕ) (hn : Poly B n) (x : I → ℕ → Word)
    (step : Fast (fun a : Rounds n => B a.1)
      (fun a => x a.1 a.2.val) (fun a => flag (n a.1) a.2.val :: x a.1 (a.2.val+1))) :
    Fast B (fun i => x i 0) (fun i => x i (n i+1))

end Lax633021.BitComputations
end
