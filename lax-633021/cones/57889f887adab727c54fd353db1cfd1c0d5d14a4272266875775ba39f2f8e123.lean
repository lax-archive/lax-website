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

abbrev Tables (X K I : Type) (d : ℕ) := I → Grid X d → K

abbrev System (X K I J : Type) (d : ℕ) := Tables X K I d → Tables X K J d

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
end Lax633021.GridRouting
end

-- Lax633021.GridSwitch
section
namespace Lax633021.GridSwitch

open GridRouting GridGap GridIdentities TensorTest

variable {X K : Type} [Field K] {H : Finset X} {d : ℕ}

structure Network (H : Finset X) (K : Type) (d : ℕ) where
  axis : Fin (2*d) → Fin d
  mask : Fin (2*d) → X → Grid X d → K

noncomputable def gate (N : Network H K d) (j : Fin (2*d)) (f : Grid X d → K)
    (z : Grid X d) :=
  ∑ i ∈ H, N.mask j i z * f (fix d (N.axis j) i z)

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

end Lax633021.FormulaGrid
end
