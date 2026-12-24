-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Prod.Lex
import Mathlib.Data.Rat.Cast.Order
import Mathlib.Data.Rat.Floor
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Card
import Mathlib.Logic.Relation
import Mathlib.Order.Interval.Set.Disjoint
import Mathlib.Topology.Connected.Basic
import Mathlib.Topology.Instances.Real.Lemmas
import Mathlib.Topology.Order.DenselyOrdered

-- Lax610153.Ranking
section
namespace Lax610153.Ranking

structure Interval (α : Type*) where
  lo : α
  hi : α

structure Box (α : Type*) where
  x : Interval α
  y : Interval α

end Lax610153.Ranking
end

-- Lax610153.Definitions
section
namespace Lax610153.Definitions

open Lax610153.Ranking

abbrev Point := ℝ × ℝ

abbrev Region := Set Point

def proper {α : Type} [LT α] (B : Box α) : Prop :=
  B.x.lo < B.x.hi ∧ B.y.lo < B.y.hi

variable {n : ℕ}

end Lax610153.Definitions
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

def openBox (B : Box ℝ) : Region :=
  Set.Ioo B.x.lo B.x.hi ×ˢ Set.Ioo B.y.lo B.y.hi

variable {ι : Type}

end Lax610153.Spines
end

-- Lax610153.Combs
section
namespace Lax610153.Combs
end Lax610153.Combs
end

-- Lax610153.Regions
section
namespace Lax610153.Regions

open Lax610153.Ranking Lax610153.Definitions

def boxSet (A : Box ℝ) : Region :=
  Set.Icc A.x.lo A.x.hi ×ˢ Set.Icc A.y.lo A.y.hi

def IsRegion (P : Region) : Prop :=
  ∃ (k : ℕ) (A : Fin k → Box ℝ), (∀ i, proper (A i)) ∧ P = ⋃ i, boxSet (A i)

def offset (p t : ℝ) (positive : Bool) : ℝ := if positive then p + t else p - t

end Lax610153.Regions
end

-- Lax610153.Extensions
section
namespace Lax610153.Extensions

open Lax610153.Definitions Lax610153.Ranking Lax610153.Spines

open Lax610153.Combs Lax610153.Regions

structure Rod where
  label : ℕ
  bar : Segment

def drawing (D : Set Rod) : Region := ⋃ i ∈ D, points i.bar

structure Tip where
  rod : Rod
  high : Bool

def along (s : Segment) (x : ℝ) : Point :=
  if s.vertical then (s.level, x) else (x, s.level)

noncomputable def position (e : Tip) (t : ℝ) : ℝ :=
  if e.high then e.rod.bar.hi + t else e.rod.bar.lo - t

noncomputable def ray (e : Tip) (t : ℝ) : Point := along e.rod.bar (position e t)

def rim (B : Box ℝ) : Region := boxSet B \ openBox B

structure Stroke where
  tip : Tip
  len : ℝ
  pos : 0 < len

def ink (w : Stroke) : Region := ray w.tip '' Set.Icc 0 w.len

def walls (B : Box ℝ) (D : Set Rod) (E : Set Stroke) : Region :=
  rim B ∪ drawing D ∪ ⋃ w ∈ E, ink w

end Lax610153.Extensions
end

-- Lax610153.Lines
section
namespace Lax610153.Lines

open Lax610153.Definitions Lax610153.Spines Lax610153.Extensions

def extended (i : Rod) (E : Set Stroke) : Region :=
  points i.bar ∪ ⋃ w ∈ {w ∈ E | w.tip.rod = i}, ink w

end Lax610153.Lines
end

-- Lax610153.Mixed
section
namespace Lax610153.Mixed
end Lax610153.Mixed
end

-- Lax610153.Sectors
section
namespace Lax610153.Sectors

open Lax610153.Definitions Lax610153.Ranking Lax610153.Spines

open Lax610153.Regions Lax610153.Extensions Lax610153.Lines Lax610153.Mixed

def edge (I : Interval ℝ) (a : Bool) := if a then I.lo else I.hi

noncomputable def shift (p : Point) (v a : Bool) (s : ℝ) : Point :=
  if v then (p.1, offset p.2 s a) else (offset p.1 s a, p.2)

def Branch (W : Region) (p : Point) (v a : Bool) : Prop :=
  ∃ t : ℝ, 0 < t ∧ ∀ s ∈ Set.Icc 0 t, shift p v a s ∈ W

def Base (M : Set Rod) (i : Rod) (p : Point) : Prop :=
  p ∈ points i.bar ∧ ∃ k ∈ M, i.label = k.label ∧ p ∈ points k.bar

end Lax610153.Sectors
end

-- Lax610153.Groups
section
namespace Lax610153.Groups

open Lax610153.Definitions Lax610153.Ranking Lax610153.Extensions

open Lax610153.Sectors Lax610153.Mixed

abbrev Cell := Box ℝ

end Lax610153.Groups
end

-- Lax610153.Patterns
section
namespace Lax610153.Patterns

open Lax610153.Definitions Lax610153.Ranking Lax610153.Extensions Lax610153.Sectors

open Lax610153.Groups Lax610153.Mixed

def coord (p : Point) (v : Bool) := if v then p.1 else p.2

end Lax610153.Patterns
end

-- Lax610153.Orders
section
namespace Lax610153.Orders
end Lax610153.Orders
end

-- Lax610153.Panels
section
namespace Lax610153.Panels

open Lax610153.Definitions Lax610153.Extensions Lax610153.Regions

open Lax610153.Groups Lax610153.Sectors Lax610153.Mixed

def area (C : Set Cell) : Region := ⋃ R ∈ C, boxSet R

structure Grouping (B : Cell) (W : Region) (F : Finset Cell)
    (U : Set (Set Cell)) : Prop where
  finite : U.Finite
  nonempty : ∀ C ∈ U, C.Nonempty
  partition : ⋃₀ U = (F : Set Cell)
  distinct : U.PairwiseDisjoint id
  region : ∀ C ∈ U, IsRegion (area C)
  inside : ∀ C ∈ U, area C ⊆ boxSet B
  cover : ∀ p ∈ boxSet B, ∃ C ∈ U, p ∈ area C
  disjoint : U.PairwiseDisjoint (fun C => interior (area C))
  boundary : ∀ C ∈ U, frontier (area C) ⊆ W
  connected : ∀ C ∈ U, IsConnected (area C)

end Lax610153.Panels
end

-- Lax610153.Banks
section
namespace Lax610153.Banks

open Lax610153.Definitions Lax610153.Extensions Lax610153.Regions

open Lax610153.Groups Lax610153.Patterns

def positive (i : Rod) (R : Cell) : Prop :=
  ∀ p ∈ boxSet R, i.bar.level ≤ coord p i.bar.vertical

def negative (i : Rod) (R : Cell) : Prop :=
  ∀ p ∈ boxSet R, coord p i.bar.vertical ≤ i.bar.level

end Lax610153.Banks
end

-- Lax610153.Arms
section
namespace Lax610153.Arms

open Lax610153.Definitions Lax610153.Ranking Lax610153.Spines Lax610153.Extensions

open Lax610153.Regions Lax610153.Groups Lax610153.Patterns Lax610153.Sectors

def normalAxis (R : Cell) (v : Bool) : Interval ℝ := if v then R.x else R.y

def Faces (R : Cell) (i : Rod) : Prop :=
  ∃ a, edge (normalAxis R i.bar.vertical) a = i.bar.level

def PathTo (x y : ℝ) (a : Bool) : Set ℝ :=
  if a then Set.Ioc x y else Set.Ico y x

def tipCoord (e : Tip) := if e.high then e.rod.bar.hi else e.rod.bar.lo

def arm (e : Tip) (x : ℝ) : Region :=
  along e.rod.bar '' PathTo x (tipCoord e) e.high

def AtBase (M : Set Rod) (i : Rod) (x : ℝ) : Prop := Base M i (along i.bar x)

def supported (e : Tip) (x : ℝ) (P : Region) : Prop :=
  arm e x ⊆ interior P ∧ ∀ a : Bool, Branch (frontier P) (along e.rod.bar x) (!e.rod.bar.vertical) a

end Lax610153.Arms
end

-- Lax610153.Fragments
section
namespace Lax610153.Fragments

open Lax610153.Extensions Lax610153.Sectors Lax610153.Mixed Lax610153.Groups

open Lax610153.Orders Lax610153.Arms Lax610153.Panels

def missed (M : Set Rod) (E : Set Stroke) (U : Set (Set Cell)) : Set Stroke :=
  {w ∈ E | w.tip.rod ∉ M ∧ ¬ ∃ x, AtBase M w.tip.rod x ∧
    ∃ C ∈ U, supported w.tip x (area C)}

def protrusions (M : Set Rod) (E : Set Stroke) (C : Set Cell) : Set Stroke :=
  {w ∈ E | w.tip.rod ∉ M ∧ ∃ x, AtBase M w.tip.rod x ∧
    (arm w.tip x ∩ interior (area C)).Nonempty ∧ ¬supported w.tip x (area C)}

end Lax610153.Fragments
end

-- Lax610153.Ports
section
namespace Lax610153.Ports

open Lax610153.Extensions Lax610153.Groups Lax610153.Arms Lax610153.Mixed

open Lax610153.Sectors Lax610153.Orders Lax610153.Patterns

def spanOf (R : Cell) (v : Bool) : Set ℝ :=
  Set.Icc (normalAxis R (!v)).lo (normalAxis R (!v)).hi

def port (C : Set Cell) (i : Rod) : Set ℝ :=
  {t | ∃ R ∈ C, Faces R i ∧ t ∈ spanOf R i.bar.vertical}

end Lax610153.Ports
end

-- Lax610153.PanelLemma
section
namespace Lax610153.PanelLemma

open Lax610153.Definitions Lax610153.Extensions Lax610153.Regions Lax610153.Lines

open Lax610153.Groups Lax610153.Panels Lax610153.Arms Lax610153.Fragments

open Lax610153.Ports Lax610153.Banks

def sameBank (C K : Set Cell) (i : Rod) : Prop :=
  ((∀ R ∈ C, positive i R) ∧ (∀ Q ∈ K, positive i Q)) ∨
  ((∀ R ∈ C, negative i R) ∧ (∀ Q ∈ K, negative i Q))

structure PanelTiling (B : Cell) (D M : Set Rod) (E : Set Stroke)
    (F : Finset Cell) (U : Set (Set Cell)) (P : Set Cell → Set Rod) : Prop where
  tiling : Grouping B (walls B D E) F U
  count : U.ncard ≤ 40 * M.ncard
  clear : ∀ C ∈ U, Disjoint (interior (area C)) (drawing M)
  portCount : ∀ C ∈ U, (P C).Finite ∧ (P C).ncard ≤ 2
  portData : ∀ C ∈ U, ∀ i ∈ P C, i ∈ M ∧
    (∃ l r, l < r ∧ port C i = Set.Icc l r) ∧
    ((∀ R ∈ C, positive i R) ∨ (∀ R ∈ C, negative i R)) ∧
    (∀ t ∈ port C i, along i.bar t ∈ frontier (area C) ∧ along i.bar t ∈ extended i E)
  separate : ∀ C ∈ U, ∀ K ∈ U, C ≠ K → ∀ i ∈ P C, i ∈ P K → sameBank C K i →
    Disjoint (interior (port C i)) (interior (port K i))
  bases : ∀ w ∈ E, w.tip.rod ∉ M → ∀ x, AtBase M w.tip.rod x →
    ∀ C ∈ U, supported w.tip x (area C) →
      ∃ i ∈ P C, i.label = w.tip.rod.label ∧ w.tip.rod.bar.level ∈ interior (port C i) ∧
        along w.tip.rod.bar x = along i.bar w.tip.rod.bar.level
  losses : (missed M E U).ncard ≤ 64 * M.ncard
  extra : ∀ C ∈ U, (protrusions M E C).ncard ≤ 2

end Lax610153.PanelLemma
end
