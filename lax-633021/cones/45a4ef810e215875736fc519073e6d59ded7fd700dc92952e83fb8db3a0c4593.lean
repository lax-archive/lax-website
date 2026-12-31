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

variable [Fintype X]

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

end Lax633021.LineChecks
end
