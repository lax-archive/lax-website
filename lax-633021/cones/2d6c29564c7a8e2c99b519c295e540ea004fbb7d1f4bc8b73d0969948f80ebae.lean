-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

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

abbrev Clause (n : ℕ) := List (Literal n)

structure Formula where
  numVars : ℕ
  clauses : List (Clause numVars)

def WidthAtMost (k : ℕ) (F : Formula) : Prop :=
  ∀ clause ∈ F.clauses, clause.length ≤ k

def encodeNat (n : ℕ) : List Bool := List.replicate n true ++ [false]

def encodeLiteral {n : ℕ} (literal : Literal n) : List Bool :=
  encodeNat literal.1.val ++ [literal.2]

def encodeClause {n : ℕ} (clause : Clause n) : List Bool :=
  encodeNat clause.length ++ clause.flatMap encodeLiteral

def encode (F : Formula) : List Bool :=
  encodeNat F.numVars ++ encodeNat F.clauses.length ++ F.clauses.flatMap encodeClause

end Lax489179.Satisfiability
end

-- Lax633021.WeakETH
section
namespace Lax633021.WeakETH

open Lax489179.Satisfiability Lax489179.TuringMachine

def size (F : Formula) : ℕ := F.numVars + F.clauses.length

end Lax633021.WeakETH
end

-- Lax956329.Instances
section
namespace Lax956329.Instances
end Lax956329.Instances
end

-- Lax633021.PowerClasses
section
namespace Lax633021.PowerClasses
end Lax633021.PowerClasses
end

-- Lax633021.ClauseTriangles
section
namespace Lax633021.ClauseTriangles

open Lax489179.Satisfiability Lax956329.Instances PowerClasses

open scoped Classical

abbrev Row (P : Formula) := Fin P.clauses.length

abbrev NonemptyRows (P : Formula) := ∀ i : Row P, P.clauses.get i ≠ []

def pad {n : ℕ} (c : Clause n) (h : c ≠ []) : Fin 3 → Literal n :=
  match c with
  | [] => False.elim (h rfl)
  | [x] => ![x,x,x]
  | [x,y] => ![x,y,y]
  | x :: y :: z :: _ => ![x,y,z]

end Lax633021.ClauseTriangles
end

-- Lax633021.ClauseLayout
section
namespace Lax633021.ClauseLayout

open Lax489179.Satisfiability ClauseTriangles

variable {A : Type} {P : Formula}

structure Layout (A : Type) where
  rotate : Equiv.Perm A
  link : Equiv.Perm A
  sign : A → Bool

abbrev Slots (P : Formula) := Row P × Fin 3

def lit (h : NonemptyRows P) (i : Slots P) :=
  pad (P.clauses.get i.1) (h i.1) i.2

def Represents (h : NonemptyRows P) (e : Slots P ↪ A) (L : Layout A) :=
  (∀ i, L.sign (e i) = (lit h i).2) ∧
  (∀ i, L.rotate (e i) = e (i.1,i.2+1)) ∧
  (∀ x, x ∉ Set.range e → L.sign x = false ∧ L.rotate x = x ∧ L.link x = x) ∧
  (∀ i, ∃ j, L.link (e i) = e j ∧ (lit h i).1 = (lit h j).1) ∧
  ∀ b : A → Bool, (∀ x, b (L.link x) = b x) →
    ∀ i j, (lit h i).1 = (lit h j).1 → b (e i) = b (e j)

end Lax633021.ClauseLayout
end

-- Lax633021.TensorTest
section
namespace Lax633021.TensorTest

open Polynomial

open scoped Classical

abbrev Grid (X : Type) : ℕ → Type
  | 0 => Unit
  | d+1 => X × Grid X d

variable {X K : Type} [Field K] {d : ℕ}

def Line (v : X → K) (h : ℕ) (f : X → K) :=
  ∃ p : K[X], p.degree < h ∧ ∀ i, p.eval (v i) = f i

def Code (v : X → K) (h : ℕ) : (d : ℕ) → (Grid X d → K) → Prop
  | 0, _ => True
  | d+1, f => (∀ i : X, Code v h d (fun z => f (i,z))) ∧
      ∀ z : Grid X d, Line v h (fun i => f (i,z))

variable [Fintype X]

end Lax633021.TensorTest
end

-- Lax633021.GridIdentities
section
namespace Lax633021.GridIdentities

open TensorTest

variable {X K : Type} [Field K] {d : ℕ}

def coord : (d : ℕ) → Fin d → Grid X d → X
  | 0, i, _ => Fin.elim0 i
  | d+1, i, z => Fin.cases z.1 (fun j => coord d j z.2) i

end Lax633021.GridIdentities
end

-- Lax633021.GridGap
section
namespace Lax633021.GridGap

open TensorTest GridIdentities

open scoped Classical

variable {X K I J : Type} [Field K] {d : ℕ}

def fix : (d : ℕ) → Fin d → X → Grid X d → Grid X d
  | 0, i, _, _ => Fin.elim0 i
  | d+1, i, a, z => Fin.cases (a,z.2) (fun j => (z.1,fix d j a z.2)) i

variable [Fintype X]

variable [Fintype I] [Fintype J]

end Lax633021.GridGap
end

-- Lax633021.GridRouting
section
namespace Lax633021.GridRouting

open TensorTest GridGap

variable {X : Type} {d : ℕ}

def Changes (i : Fin d) (f : Grid X d → Grid X d) :=
  ∀ z, f z = fix d i (GridIdentities.coord d i (f z)) z

def Route (order : Fin (2*d) → Fin d) (π : Equiv.Perm (Grid X d))
    (F : ℕ → Grid X d → Grid X d) :=
  F 0 = id ∧ F (2*d) = π ∧
    ∀ j : Fin (2*d), ∃ f, Changes (order j) f ∧ F (j.val+1) = F j.val ∘ f

end Lax633021.GridRouting
end

-- Lax633021.GridSwitch
section
namespace Lax633021.GridSwitch

open GridRouting GridGap GridIdentities TensorTest

variable {X K : Type} [Field K] {H : Finset X} {d : ℕ}

def embed (H : Finset X) : (d : ℕ) → Grid H d → Grid X d
  | 0, _ => ()
  | d+1, z => (z.1.val,embed H d z.2)

structure Network (H : Finset X) (K : Type) (d : ℕ) where
  axis : Fin (2*d) → Fin d
  mask : Fin (2*d) → X → Grid X d → K

noncomputable def gate (N : Network H K d) (j : Fin (2*d)) (f : Grid X d → K)
    (z : Grid X d) :=
  ∑ i ∈ H, N.mask j i z * f (fix d (N.axis j) i z)

def Implements (v : X → K) (π : Equiv.Perm (Grid H d)) (N : Network H K d) :=
  (∀ j i, Code v H.card d (N.mask j i)) ∧
    ∃ F, Route N.axis π F ∧ ∀ j : Fin (2*d),
      ∃ s, Changes (N.axis j) s ∧ F (j.val+1) = F j.val ∘ s ∧
        ∀ f z, gate N j f (embed H d z) = f (embed H d (s z))

end Lax633021.GridSwitch
end

-- Lax633021.FormulaGrid
section
namespace Lax633021.FormulaGrid

open GridSwitch ClauseLayout GridGap GridIdentities TensorTest

open Lax489179.Satisfiability ClauseTriangles

variable {X K : Type} [Field K] {H : Finset X} {d : ℕ}

def bit (b : Bool) : K := if b then 1 else 0

def routing (L : Layout (Grid H d)) : Fin 3 → Equiv.Perm (Grid H d) :=
  ![L.link,L.rotate,L.rotate]

def Configured (v : X → K) (L : Layout (Grid H d))
    (N : Fin 3 → Network H K d) (S : Grid X d → K) :=
  (∀ i, Implements v (routing L i) (N i)) ∧ Code v H.card d S ∧
    ∀ u, S (embed H d u) = bit (L.sign u)

end Lax633021.FormulaGrid
end

-- Lax633021.GridCNF
section
namespace Lax633021.GridCNF
end Lax633021.GridCNF
end

-- Lax633021.GridScale
section
namespace Lax633021.GridScale

open Lax489179.Satisfiability WeakETH GridCNF ClauseTriangles

def side (d : ℕ) := 4*2^(d^2)

def Scale (s d q : ℕ) :=
  0 < d ∧ 2^((d-1)^3) ≤ s+1 ∧ s+1 ≤ 2^(d^3) ∧
    q.Prime ∧ 4*side d < q ∧ q ≤ 8*side d

end Lax633021.GridScale
end

-- Lax633021.GridProgram
section
namespace Lax633021.GridProgram

open Lax489179.Satisfiability ClauseTriangles ClauseLayout FormulaGrid GridSwitch

open TensorTest GridScale WeakETH BitComputations

def addr {X : Type} {n : ℕ} (e : X ≃ Fin n) : (d : ℕ) → Grid X d ≃ Fin (n^d)
  | 0 => finOneEquiv.symm.trans (finCongr (pow_zero n).symm)
  | d+1 => (Equiv.prodComm X (Grid X d)).trans
    ((Equiv.prodCongr (addr e d) e).trans (finProdFinEquiv.trans (finCongr (pow_succ n d).symm)))

structure Frame where
  P : Formula
  width : WidthAtMost 3 P
  rows : NonemptyRows P
  d : ℕ
  q : ℕ
  scale : Scale (size P) d q

instance (t : Frame) : Fact t.q.Prime := ⟨t.scale.2.2.2.1⟩

abbrev K (t : Frame) := ZMod t.q

abbrev Space (t : Frame) := Grid (K t) t.d

def initial (t : Frame) (m : ℕ) := Finset.univ.filter fun x : K t => x.val < m

def H (t : Frame) := initial t (side t.d)

def numeral (t : Frame) : K t ≃ Fin t.q :=
  ⟨fun x => ⟨x.val,x.val_lt⟩,fun x => x.val, ZMod.natCast_zmod_val,
    fun x => Fin.ext ((ZMod.val_natCast _ _).trans (Nat.mod_eq_of_lt x.isLt))⟩

def number (t : Frame) := addr (numeral t) t.d

structure Circuit (t : Frame) where
  e : Slots t.P ↪ Grid (H t) t.d
  L : Layout (Grid (H t) t.d)
  N : Fin 3 → Network (H t) (K t) t.d
  S : Space t → K t
  wires : Represents t.rows e L
  laws : Configured id L N S

structure Query where
  t : Frame
  z : Space t
  i : Fin 3
  j : Fin (2*t.d)
  a : K t

def packet (u : Query) :=
  encodeNat u.t.d ++ (encodeNat u.t.q ++ (encodeNat (number u.t u.z).val ++
  (encodeNat u.i.val ++ (encodeNat u.j.val ++ (encodeNat u.a.val ++ encode u.t.P)))))

def reply (c : ∀ t, Circuit t) (u : Query) :=
  encodeNat ((c u.t).S u.z).val ++
    (encodeNat (((c u.t).N u.i).axis u.j).val ++
      encodeNat (((c u.t).N u.i).mask u.j u.a u.z).val)

def cost (u : Query) := size u.t.P + u.t.q^u.t.d

axiom construct : ∃ c : ∀ t, Circuit t, Fast cost packet (reply c)

end Lax633021.GridProgram
end
