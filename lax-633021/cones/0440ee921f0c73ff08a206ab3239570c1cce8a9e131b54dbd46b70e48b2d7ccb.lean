-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Maps
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Fin.Basic
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.List.Basic
import Mathlib.Data.Nat.Factorial.Basic
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card
import Mathlib.LinearAlgebra.Lagrange
import Mathlib.Logic.Equiv.Defs
import Mathlib.Logic.Equiv.Fin.Basic

-- Lax489179.Satisfiability
section
namespace Lax489179.Satisfiability

abbrev Literal (n : ℕ) := Fin n × Bool

abbrev Clause (n : ℕ) := List (Literal n)

structure Formula where
  numVars : ℕ
  clauses : List (Clause numVars)

def Satisfiable (F : Formula) : Prop :=
  ∃ assignment : Fin F.numVars → Bool,
    ∀ clause ∈ F.clauses, ∃ literal ∈ clause, assignment literal.1 = literal.2

def WidthAtMost (k : ℕ) (F : Formula) : Prop :=
  ∀ clause ∈ F.clauses, clause.length ≤ k

end Lax489179.Satisfiability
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

instance gridFintype (X : Type) [Fintype X] : (d : ℕ) → Fintype (Grid X d)
  | 0 => inferInstanceAs (Fintype Unit)
  | d+1 => @instFintypeProd X (Grid X d) _ (gridFintype X d)

variable {X K : Type} [Field K] {d : ℕ}

def Line (v : X → K) (h : ℕ) (f : X → K) :=
  ∃ p : K[X], p.degree < h ∧ ∀ i, p.eval (v i) = f i

def Code (v : X → K) (h : ℕ) : (d : ℕ) → (Grid X d → K) → Prop
  | 0, _ => True
  | d+1, f => (∀ i : X, Code v h d (fun z => f (i,z))) ∧
      ∀ z : Grid X d, Line v h (fun i => f (i,z))

variable [Fintype X]

noncomputable def distance {Y : Type} [Fintype Y] (f g : Y → K) :=
  ∑ i, if f i = g i then 0 else (1 : ℕ)

noncomputable def whole (v : X → K) (h d : ℕ) (f : Grid X d → K) :=
  if Code v h d f then 0 else Fintype.card (Grid X d)

noncomputable def failed (v : X → K) (h : ℕ) : (d : ℕ) → (Grid X d → K) → ℕ
  | 0, f => whole v h 0 f
  | 1, f => whole v h 1 f
  | 2, f => whole v h 2 f
  | d+3, f =>
      (∑ i : X, failed v h (d+2) (fun z => f (i,z))) +
      (∑ j : X, failed v h (d+2) (fun z => f (z.1,j,z.2))) +
      (∑ k : X, failed v h (d+2) (fun z => f (z.1,z.2.1,k,z.2.2)))

def loss (d : ℕ) := 2 ^ (3 * d * d)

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

abbrev Tables (X K I : Type) (d : ℕ) := I → Grid X d → K

abbrev System (X K I J : Type) (d : ℕ) := Tables X K I d → Tables X K J d

def fix : (d : ℕ) → Fin d → X → Grid X d → Grid X d
  | 0, i, _, _ => Fin.elim0 i
  | d+1, i, a, z => Fin.cases (a,z.2) (fun j => (z.1,fix d j a z.2)) i

variable [Fintype X]

variable [Fintype I] [Fintype J]

noncomputable def penalty (v : X → K) (H : Finset X) (E : System X K I J d)
    (f : Tables X K I d) (g : J → Tables X K (Fin d) d) :=
  (∑ i, failed v H.card d (f i)) +
  ∑ j, ((∑ i, failed v (2*H.card) d (g j i)) +
    distance (E f j) (fun z => ∑ i, g j i z) +
      ∑ i, ∑ a ∈ H, distance (fun z => g j i (fix d i a z)) (fun _ => 0))

def factor (q d L : ℕ) := 2^d*((L+d+q)*loss d+1)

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

abbrev Steps (d : ℕ) := Fin (2*d+1)

end Lax633021.GridSwitch
end

-- Lax633021.FormulaGrid
section
namespace Lax633021.FormulaGrid

open GridSwitch ClauseLayout GridGap GridIdentities TensorTest

open Lax489179.Satisfiability ClauseTriangles

abbrev Vars (d : ℕ) := Option (Fin 3 × Steps d)

abbrev Checks (d : ℕ) := Fin 6 ⊕ (Fin 3 × Fin (2*d))

variable {X K : Type} [Field K] {H : Finset X} {d : ℕ}

def bit (b : Bool) : K := if b then 1 else 0

def routing (L : Layout (Grid H d)) : Fin 3 → Equiv.Perm (Grid H d) :=
  ![L.link,L.rotate,L.rotate]

def Configured (v : X → K) (L : Layout (Grid H d))
    (N : Fin 3 → Network H K d) (S : Grid X d → K) :=
  (∀ i, Implements v (routing L i) (N i)) ∧ Code v H.card d S ∧
    ∀ u, S (embed H d u) = bit (L.sign u)

def lane (w : Tables X K (Vars d) d) (i : Fin 3) (j : Steps d) := w (some (i,j))

def first (w : Tables X K (Vars d) d) (i : Fin 3) := lane w i 0

def last (w : Tables X K (Vars d) d) (i : Fin 3) := lane w i (Fin.last (2*d))

def check (S : Grid X d → K) (w : Tables X K (Vars d) d) (i : Fin 6) (z : Grid X d) :=
  ![first w 0 z * first w 0 z - first w 0 z,
    first w 0 z - last w 0 z,
    (first w 0 z - S z) * (first w 0 z - S z) - first w 1 z,
    last w 1 z - first w 2 z,
    first w 1 z * last w 1 z - w none z,
    w none z * last w 2 z] i

noncomputable def equations (N : Fin 3 → Network H K d) (S : Grid X d → K) :
    System X K (Vars d) (Checks d) d :=
  fun w => Sum.elim (check S w) (fun p z =>
    lane w p.1 p.2.succ z - gate (N p.1) p.2 (lane w p.1 p.2.castSucc) z)

axiom reduction [Fintype X] [Nonempty X] (v : X → K) (hv : Function.Injective v)
    (H : Finset X) (hp : 0 < H.card) (size : 4*H.card ≤ Fintype.card X)
    (P : Formula) (hw : WidthAtMost 3 P) (h : NonemptyRows P)
    (room : P.clauses.length*3 ≤ H.card^d) :
    ∃ (e : Slots P ↪ Grid H d) (L : Layout (Grid H d))
      (N : Fin 3 → Network H K d) (S : Grid X d → K), Represents h e L ∧ Configured v L N S ∧
      let E := equations N S
      (Satisfiable P → ∃ f g, penalty v H E f g = 0) ∧
        (¬ Satisfiable P → ∀ f g, Fintype.card X ^ d ≤
          factor (Fintype.card X) d (3 + Fintype.card X^2) * penalty v H E f g)

end Lax633021.FormulaGrid
end
