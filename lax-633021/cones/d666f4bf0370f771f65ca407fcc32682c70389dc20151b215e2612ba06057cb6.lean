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

def Inside (H : Finset X) (z : Grid X d) := ∀ i, coord d i z ∈ H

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

def Sat (H : Finset X) (E : System X K I J d) :=
  ∃ f, ∀ j z, Inside H z → E f j z = 0

def fix : (d : ℕ) → Fin d → X → Grid X d → Grid X d
  | 0, i, _, _ => Fin.elim0 i
  | d+1, i, a, z => Fin.cases (a,z.2) (fun j => (z.1,fix d j a z.2)) i

variable [Fintype X]

structure Local (v : X → K) (H : Finset X) (L : ℕ) (E : System X K I J d) : Prop where
  restrict : ∀ f g, (∀ i z, Inside H z → f i z = g i z) →
    ∀ j z, Inside H z → E f j z = E g j z
  degree : ∀ f, (∀ i, Code v H.card d (f i)) → ∀ j, Code v (2*H.card) d (E f j)
  changes : ∀ f g b, (∀ i, distance (f i) (g i) ≤ b) → ∀ j, distance (E f j) (E g j) ≤ L*b

variable [Fintype I] [Fintype J]

noncomputable def penalty (v : X → K) (H : Finset X) (E : System X K I J d)
    (f : Tables X K I d) (g : J → Tables X K (Fin d) d) :=
  (∑ i, failed v H.card d (f i)) +
  ∑ j, ((∑ i, failed v (2*H.card) d (g j i)) +
    distance (E f j) (fun z => ∑ i, g j i z) +
      ∑ i, ∑ a ∈ H, distance (fun z => g j i (fix d i a z)) (fun _ => 0))

def factor (q d L : ℕ) := 2^d*((L+d+q)*loss d+1)

axiom gap [Nonempty X] (v : X → K) (hv : Function.Injective v)
    (H : Finset X) (pos : 0 < H.card) (size : 4*H.card ≤ Fintype.card X)
    (L : ℕ) (E : System X K I J d) (locality : Local v H L E) :
    (Sat H E → ∃ f g, penalty v H E f g = 0) ∧
      (¬ Sat H E → ∀ f g, Fintype.card (Grid X d) ≤
        factor (Fintype.card X) d L * penalty v H E f g)

end Lax633021.GridGap
end
