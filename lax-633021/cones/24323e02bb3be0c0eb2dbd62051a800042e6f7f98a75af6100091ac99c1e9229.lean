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
