-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Data.Fin.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Pairwise
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Finset.Prod
import Mathlib.Data.Finset.Sort
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.List.Lex
import Mathlib.Data.Prod.Lex
import Mathlib.Data.Rat.Cast.Order
import Mathlib.Data.Rat.Floor
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Card
import Mathlib.Order.Interval.Set.Disjoint
import Mathlib.Topology.Connected.Basic
import Mathlib.Topology.Instances.Real.Lemmas
import Mathlib.Topology.Order.DenselyOrdered

-- Lax610153.Ranking
section
namespace Lax610153.Ranking
end Lax610153.Ranking
end

-- Lax610153.Definitions
section
namespace Lax610153.Definitions

open Lax610153.Ranking

abbrev Point := ℝ × ℝ

abbrev Region := Set Point

variable {n : ℕ}

end Lax610153.Definitions
end

-- Lax610153.Regions
section
namespace Lax610153.Regions
end Lax610153.Regions
end

-- Lax610153.Spines
section
namespace Lax610153.Spines

open Lax610153.Definitions Lax610153.Ranking

structure Segment where
  vertical : Bool
  lo : ℝ
  hi : ℝ
  level : ℝ
  length_pos : lo < hi

def trace (a b c : ℝ) : Region := Set.Icc a b ×ˢ {c}

def points (s : Segment) : Region :=
  if s.vertical then {s.level} ×ˢ Set.Icc s.lo s.hi else trace s.lo s.hi s.level

variable {ι : Type}

end Lax610153.Spines
end

-- Lax610153.CellGrid
section
namespace Lax610153.CellGrid

open Lax610153.Definitions Lax610153.Regions Lax610153.Ranking

abbrev Site := ℤ × ℤ

def east (p : Site) : Site := (p.1+1,p.2)

def north (p : Site) : Site := (p.1,p.2+1)

def node (f g : ℤ → ℝ) (p : Site) : Point := (f p.1, g p.2)

end Lax610153.CellGrid
end

-- Lax610153.GridIndex
section
noncomputable section

namespace Lax610153.GridIndex

open Lax610153.CellGrid

open scoped Classical

abbrev Color := Fin 4

def hor (W : Finset Site) (p : Site) := ¬ (p ∈ W ↔ (p.1,p.2-1) ∈ W)

def ver (W : Finset Site) (p : Site) := ¬ (p ∈ W ↔ (p.1-1,p.2) ∈ W)

def edge (W : Finset Site) (u v : Site) :=
  (hor W u ∧ v = east u) ∨ (hor W v ∧ u = east v) ∨
  (ver W u ∧ v = north u) ∨ (ver W v ∧ u = north v)

variable {α : Type} (G : α → α → Prop) (fixed : α → Prop) (label c : α → Color)

end Lax610153.GridIndex
end

-- Lax610153.LinkChains
section
namespace Lax610153.LinkChains
end Lax610153.LinkChains
end

-- Lax610153.GridNetwork
section
noncomputable section

namespace Lax610153.GridNetwork

open Lax610153.Definitions Lax610153.Regions Lax610153.CellGrid

open Lax610153.GridIndex Lax610153.Spines Lax610153.LinkChains

open scoped Classical

def usesAxes (X Y : Finset ℤ) (u v : Site) :=
  (u.1 = v.1 ∧ u.1 ∈ X) ∨ (u.2 = v.2 ∧ u.2 ∈ Y)

def sparse {ι : Type} (S : ι → Segment) (T : Finset ι) (A : Region) :=
  (T.filter fun i => (A ∩ points (S i)).Nonempty).card ≤ 1

structure Network {ι : Type} (f g : ℤ → ℝ) (W : Finset Site)
    (S : ι → Segment) (T : Finset ι) (k : ℕ)
    (G : Site → Site → Prop) : Prop where
  sym : ∀ x y, G x y → G y x
  cells : ∀ x y, G x y → ∃ A ⊆ W, edge A x y
  support : ∃ (X Y : Finset ℤ) (Z : Region), X.card ≤ k+3 ∧ Y.card ≤ k+3 ∧ sparse S T Z ∧
    ∀ x y, G x y → ¬edge W x y → usesAxes X Y x y ∧ Set.uIcc (node f g x) (node f g y) ⊆ Z

end Lax610153.GridNetwork
end
