-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Group.Defs
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Maps
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Fin.Basic
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.List.Basic
import Mathlib.Data.Nat.Factorial.Basic
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card
import Mathlib.LinearAlgebra.Lagrange
import Mathlib.Logic.Equiv.Defs
import Mathlib.Logic.Equiv.Fin.Basic

-- Lax633021.BooleanBlocks
section
namespace Lax633021.BooleanBlocks

variable {U K : Type}

abbrev Block (V : Type) := List (List (V × Bool))

def Valid (B : Block U) := ∀ c ∈ B, 0 < c.length ∧ c.length ≤ 3

def Holds (B : Block U) (x : U → Bool) :=
  ∀ c ∈ B, ∃ l ∈ c, x l.1 = l.2

def Certified (M : ℕ) (P : (U → Bool) → Prop) :=
  ∃ (A : Type) (_ : Fintype A) (B : Block (U ⊕ A)),
    Fintype.card A ≤ M ∧ B.length ≤ M ∧ Valid B ∧
      ∀ x, P x ↔ ∃ y, Holds B (Sum.elim x y)

def cost (q : ℕ) := (q+1)^3

end Lax633021.BooleanBlocks
end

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

-- Lax633021.PointChecks
section
namespace Lax633021.PointChecks

open LineChecks FormulaGrid GridGap GridSwitch TensorTest ClauseLayout

open ClauseTriangles Lax489179.Satisfiability

variable {X K I J : Type} [Field K] {d : ℕ}

def Accept (v : X → K) (H : Finset X) (E : System X K I J d)
    (f : Tables X K I d) (g : J → Tables X K (Fin d) d) (z : Grid X d) :=
  (∀ i, Lines v H.card (f i) z) ∧
    ∀ j, (∀ i, Lines v (2*H.card) (g j i) z) ∧ E f j z = ∑ i, g j i z ∧
      ∀ i a, a ∈ H → g j i (fix d i a z) = 0

end Lax633021.PointChecks
end

-- Lax633021.LocalBlocks
section
namespace Lax633021.LocalBlocks

open TensorTest GridGap GridSwitch FormulaGrid PointChecks BooleanBlocks

open scoped Classical

variable {X K : Type} {d : ℕ}

def Near (z p : Grid X d) := p = z ∨ ∃ i a, p = fix d i a z

abbrev Label (d : ℕ) := Vars d ⊕ (Checks d × Fin d)

abbrev Bits (K : Type) (z : Grid X d) := Label d × {p // Near z p} × K

variable [Field K] [Fintype K]

def decode (b : K → Bool) : K := ∑ k, if b k then k else 0

noncomputable def value (z : Grid X d) (x : Bits K z → Bool) (l : Label d)
    (p : Grid X d) : K :=
  if h : Near z p then decode fun k => x (l,⟨p,h⟩,k) else 0

noncomputable def Test (v : X → K) (H : Finset X) (N : Fin 3 → Network H K d)
    (S : Grid X d → K) (z : Grid X d) (x : Bits K z → Bool) :=
  Accept v H (equations N S) (fun i => value z x (.inl i))
    (fun j i => value z x (.inr (j,i))) z

def addends (s b : ℕ) := 1+s*(b+1)

def readSize (k : ℕ) := addends k 1

def compareSize (k a b : ℕ) := cost k*(a+b+1)+1

def lineSize (d q k : ℕ) :=
  d*(q*compareSize k (readSize k) (addends q (readSize k+2)))

def equationSize (q k : ℕ) :=
  5*readSize k + 10 + addends q (readSize k+2)

def blockSize (d q k : ℕ) :=
  (1+3*(2*d+1))*lineSize d q k + (6+3*(2*d))*
    (d*lineSize d q k +
      (compareSize k (equationSize q k) (addends d (readSize k)) +
        d*(q*compareSize k (readSize k) 1)))

axiom localize [Fintype X] (v : X → K) (hv : Function.Injective v) (H : Finset X)
    (hs : 2*H.card ≤ Fintype.card X) (N : Fin 3 → Network H K d)
    (S : Grid X d → K) (z : Grid X d) :
    Certified (blockSize d (Fintype.card X) (Fintype.card K)) (Test v H N S z)

end Lax633021.LocalBlocks
end
