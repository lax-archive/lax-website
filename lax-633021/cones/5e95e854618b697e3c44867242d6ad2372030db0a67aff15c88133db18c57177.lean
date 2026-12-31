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

end Lax489179.Satisfiability
end

-- Lax633021.ClauseTriangles
section
namespace Lax633021.ClauseTriangles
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
