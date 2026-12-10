-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Convex.StdSimplex
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.Nat.Log
import Mathlib.Topology.Constructions.SumProd

-- Lax919488.FacePairings
section
namespace Lax919488.FacePairings.Diagram.Gluing
end Lax919488.FacePairings.Diagram.Gluing

namespace Lax919488.FacePairings

abbrev Corner (d : ℕ) := Fin (d+1)

/-- A side of a gluing. Its frame sends the reference facet opposite 0
to the chosen facet of the cell. -/
structure Side (d : ℕ) (V : Type) where
  cell : V
  frame : Equiv.Perm (Corner d)

/-- The two sides of each gluing are indexed by false and true. -/
structure Diagram (d : ℕ) (V E : Type) where
  side : E → Bool → Side d V

end Lax919488.FacePairings
end

-- Lax919488.StackedPillows
section
namespace Lax919488.StackedPillows

open FacePairings

abbrev Cell (V E : Type) (s : ℕ) := V ⊕ (E × Fin (2*s))

abbrev Joint (d : ℕ) (E : Type) (s : ℕ) := E × (Fin (s+1) ⊕ (Fin s × Fin d))

def leftHalf {s : ℕ} (j : Fin s) : Fin (2*s) := ⟨2*j.val, by omega⟩

def rightHalf {s : ℕ} (j : Fin s) : Fin (2*s) := ⟨2*j.val+1, by omega⟩

def originalSide {d s : ℕ} {V E : Type} (a : Side d V) : Side d (Cell V E s) :=
  ⟨.inl a.cell, a.frame⟩

def seam {d : ℕ} {V E : Type} (T : Diagram d V E) (s : ℕ) (e : E) (j : Fin (s+1)) :
    Bool → Side d (Cell V E s)
  | false => if h : j.val = 0 then originalSide (T.side e false)
      else ⟨.inr (e,rightHalf ⟨j.val-1,by omega⟩), 1⟩
  | true => if h : j.val < s then ⟨.inr (e,leftHalf ⟨j.val,h⟩), 1⟩
      else originalSide (T.side e true)

def refine {d : ℕ} {V E : Type} (T : Diagram d V E) (s : ℕ) :
    Diagram d (Cell V E s) (Joint d E s) where
  side
    | (e,.inl j), b => seam T s e j b
    | (e,.inr (j,i)), b =>
      ⟨.inr (e, if b then rightHalf j else leftHalf j), Equiv.swap 0 i.succ⟩

end Lax919488.StackedPillows
end
