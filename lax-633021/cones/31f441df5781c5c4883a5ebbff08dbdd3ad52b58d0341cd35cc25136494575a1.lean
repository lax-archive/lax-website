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

end Lax633021.TensorTest
end

-- Lax633021.GridIdentities
section
namespace Lax633021.GridIdentities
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

-- Lax633021.LineChecks
section
namespace Lax633021.LineChecks

open TensorTest GridGap

open scoped Classical

variable {X K : Type} [Field K] {d : ℕ}

def Lines (v : X → K) (h : ℕ) (f : Grid X d → K) (z : Grid X d) :=
  ∀ i, Line v h (fun a => f (fix d i a z))

noncomputable def mistakes {Y : Type} [Fintype Y] (P : Y → Prop) :=
  ∑ z, if P z then (0 : ℕ) else 1

axiom count [Fintype X] [Nonempty X] (v : X → K) (h : ℕ) (d : ℕ)
    (f : Grid X d → K) :
    (Code v h d f ↔ ∀ z, Lines v h f z) ∧
      failed v h d f ≤ 3^d*Fintype.card X^2 * mistakes (Lines v h f)

end Lax633021.LineChecks
end
