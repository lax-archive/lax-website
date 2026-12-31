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

def count (U M : ℕ) := ((U+M)*2)^((M+1)*3)

abbrev BlockNo (U M : ℕ) := Fin (count U M)

def sign (a : Fin 2) := decide (a.val = 1)

def answer {n : ℕ} (x : Fin (2^n)) (j : Fin n) :=
  sign (finFunctionFinEquiv.symm x j)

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

def expense (U M : ℕ) := 2^(((U+M)*2)*((M+1)*3)+U+M)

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

axiom choose : ∃ b : ∀ l : Local, BlockNo l.U l.M,
    (∀ l, Represents (b l) l.P) ∧
      Fast (fun l => expense l.U l.M) packet (fun l => encodeNat (b l).val)

end Lax633021.DenseBlocks
end
