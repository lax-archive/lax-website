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

def Witness (H : Finset X) (f : Grid X d → K) (g : Fin d → Grid X d → K) :=
  (∀ z, f z = ∑ i, g i z) ∧
    ∀ i z, coord d i z ∈ H → g i z = 0

axiom certify (v : X → K) (hv : Function.Injective v) (H : Finset X)
    (h : ℕ) (hh : H.card ≤ h) (f : Grid X d → K) (hf : Code v h d f) :
    (∀ z, Inside H z → f z = 0) ↔
      ∃ g : Fin d → Grid X d → K, (∀ i, Code v h d (g i)) ∧ Witness H f g

end Lax633021.GridIdentities
end
