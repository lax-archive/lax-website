-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Nat.Factorial.Basic
import Mathlib.LinearAlgebra.Lagrange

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

def Inside (H : Finset X) (z : Grid X d) := ∀ i, coord d i z ∈ H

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

abbrev Steps (d : ℕ) := Fin (2*d+1)

def Chain (N : Network H K d) (w : Steps d → Grid X d → K) :=
  ∀ (j : Fin (2*d)) z, Inside H z →
    w j.succ z = gate N j (w j.castSucc) z

axiom transmit {v : X → K} (π : Equiv.Perm (Grid H d)) (N : Network H K d)
    (ok : Implements v π N) (a b : Grid H d → K) :
    (∀ u, b u = a (π u)) ↔
      ∃ w, Chain N w ∧ (∀ u, w 0 (embed H d u) = a u) ∧
        ∀ u, w (Fin.last (2*d)) (embed H d u) = b u

end Lax633021.GridSwitch
end
