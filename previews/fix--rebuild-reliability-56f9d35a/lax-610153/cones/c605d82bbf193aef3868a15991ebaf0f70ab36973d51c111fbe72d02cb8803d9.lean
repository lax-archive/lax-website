-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Max
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.Option
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Int.Interval
import Mathlib.Data.Prod.Lex
import Mathlib.Data.Rat.Cast.Order
import Mathlib.Data.Rat.Floor
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Card
import Mathlib.Logic.Relation
import Mathlib.Order.Hom.Basic
import Mathlib.Order.Interval.Set.Disjoint
import Mathlib.Order.Interval.Set.OrdConnectedComponent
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

def turn (s : Segment) : Segment := { s with vertical := !s.vertical }

def trace (a b c : ℝ) : Region := Set.Icc a b ×ˢ {c}

def points (s : Segment) : Region :=
  if s.vertical then {s.level} ×ˢ Set.Icc s.lo s.hi else trace s.lo s.hi s.level

/-- Projections of both endpoints onto the second axis. -/
def heights (s : Segment) : Set ℝ :=
  if s.vertical then {s.lo, s.hi} else {s.level}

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

def Separate (s t : Segment) : Prop :=
  Disjoint (heights s) (heights t) ∧ Disjoint (heights (turn s)) (heights (turn t))

/-- Local data retained for the extension procedure. -/
structure Diagram (B : Box ℝ) (D : Set Rod) : Prop where
  finite : D.Finite
  inside : ∀ i ∈ D, points i.bar ⊆ openBox B
  generic : ∀ i ∈ D, ∀ j ∈ D, i ≠ j → Separate i.bar j.bar
  apart : ∀ i ∈ D, ∀ j ∈ D, i.label ≠ j.label → Disjoint (points i.bar) (points j.bar)
  base : ∀ i ∈ D, ∀ j ∈ D, i.label = j.label → i.bar.vertical ≠ j.bar.vertical →
    j.bar.level ∈ Set.Ioo i.bar.lo i.bar.hi

structure Tip where
  rod : Rod
  high : Bool

def tips (D : Set Rod) : Set Tip := {e | e.rod ∈ D}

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

def target (B : Box ℝ) (D : Set Rod) (E : Set Stroke) (e : Tip) : Region :=
  rim B ∪ drawing {j ∈ D | j.label ≠ e.rod.label} ∪ ⋃ w ∈ E, ink w

def First (B : Box ℝ) (D : Set Rod) (E : Set Stroke) (w : Stroke) : Prop :=
  ray w.tip w.len ∈ target B D E w.tip ∧
  ∀ t ∈ Set.Ico 0 w.len, ray w.tip t ∉ target B D E w.tip

/-- Only a first permitted contact can extend the current drawing. -/
inductive Drawn (B : Box ℝ) (D : Set Rod) : Set Stroke → Prop where
  | start : Drawn B D ∅
  | next {E : Set Stroke} {w : Stroke} : Drawn B D E → w.tip ∈ tips D → w.tip ∉ Stroke.tip '' E →
      First B D E w → Drawn B D (insert w E)

def Complete (B : Box ℝ) (D : Set Rod) (E : Set Stroke) : Prop :=
  Drawn B D E ∧ Stroke.tip '' E = tips D

end Lax610153.Extensions
end

-- Lax610153.Tiling
section
namespace Lax610153.Tiling

open Lax610153.Definitions Lax610153.Ranking Lax610153.Spines

open Lax610153.Regions Lax610153.Extensions

structure Tile (B : Box ℝ) (W : Region) (R : Box ℝ) : Prop where
  size : proper R
  inside : boxSet R ⊆ boxSet B
  empty : Disjoint (openBox R) W
  sides : rim R ⊆ W

end Lax610153.Tiling
end

-- Lax610153.Lines
section
namespace Lax610153.Lines

open Lax610153.Definitions Lax610153.Spines Lax610153.Extensions

def onLine (s t : Segment) : Prop := t.vertical = s.vertical ∧ t.level = s.level

def extended (i : Rod) (E : Set Stroke) : Region :=
  points i.bar ∪ ⋃ w ∈ {w ∈ E | w.tip.rod = i}, ink w

end Lax610153.Lines
end

-- Lax610153.Mixed
section
namespace Lax610153.Mixed

open Lax610153.Definitions Lax610153.Ranking Lax610153.Spines

open Lax610153.Extensions Lax610153.Lines

def carries (B : Box ℝ) (D : Set Rod) (E : Set Stroke) (s : Segment) : Option ℕ → Prop
  | none => points s ⊆ rim B
  | some n => (∃ p ∈ points s, p ∈ openBox B) ∧
      ∃ i ∈ D, i.label = n ∧ onLine s i.bar ∧ points s ⊆ extended i E

structure Labels where
  south : Option ℕ
  east : Option ℕ
  north : Option ℕ
  west : Option ℕ

def labelled (B : Box ℝ) (D : Set Rod) (E : Set Stroke)
    (R : Box ℝ) (h : proper R) (a : Labels) : Prop :=
  carries B D E ⟨false,R.x.lo,R.x.hi,R.y.lo,h.1⟩ a.south ∧
  carries B D E ⟨true,R.y.lo,R.y.hi,R.x.hi,h.2⟩ a.east ∧
  carries B D E ⟨false,R.x.lo,R.x.hi,R.y.hi,h.1⟩ a.north ∧
  carries B D E ⟨true,R.y.lo,R.y.hi,R.x.lo,h.2⟩ a.west

end Lax610153.Mixed
end

-- Lax610153.Rotate
section
namespace Lax610153.Rotate

open Lax610153.Extensions Lax610153.Spines Lax610153.Combs

/-- One marked spine for each label. Every other rod of that
label is an assigned perpendicular segment. -/
structure SpinesOf (D M : Set Rod) : Prop where
  sub : M ⊆ D
  labels : Set.InjOn Rod.label M
  tooth : ∀ i ∈ D, ∃ j ∈ M, i.label = j.label ∧
    (i = j ∨ i.bar.vertical ≠ j.bar.vertical)

end Lax610153.Rotate
end

-- Lax610153.Sectors
section
namespace Lax610153.Sectors

open Lax610153.Definitions Lax610153.Ranking Lax610153.Spines

open Lax610153.Regions Lax610153.Extensions Lax610153.Lines Lax610153.Mixed

abbrev Dir := Bool × Bool

def edge (I : Interval ℝ) (a : Bool) := if a then I.lo else I.hi

def corner (R : Box ℝ) (d : Dir) : Point := (edge R.x d.1, edge R.y d.2)

def horizontal (L : Labels) (d : Dir) := if d.2 then L.south else L.north

def vertical (L : Labels) (d : Dir) := if d.1 then L.west else L.east

def MixedAt (L : Labels) (d : Dir) := horizontal L d ≠ vertical L d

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

def sign (d : Dir) (v : Bool) := if v then d.1 else d.2

def spineAt (M : Set Rod) (a : Option ℕ) (v : Bool) (x : ℝ) : Prop :=
  ∃ i ∈ M, some i.label = a ∧ i.bar.vertical = v ∧ i.bar.level = x

def axisOf (M : Set Rod) (A : Set (Option ℕ)) (v : Bool) (x : ℝ) : Prop :=
  ∃ a ∈ A, spineAt M a v x

end Lax610153.Patterns
end

-- Lax610153.Atlas
section
namespace Lax610153.Atlas

open Lax610153.Definitions Lax610153.Extensions Lax610153.Lines Lax610153.Tiling

open Lax610153.Rotate Lax610153.Mixed Lax610153.Groups Lax610153.Sectors

structure Plan (B : Cell) (D M : Set Rod) (E : Set Stroke)
    (F : Finset Cell) (L : Cell → Labels) : Prop where
  size : proper B
  diagram : Diagram B D
  spines : SpinesOf D M
  done : Complete B D E
  tiles : ∀ R, R ∈ F ↔ Tile B (walls B D E) R
  labels : ∀ R (t : Tile B (walls B D E) R), labelled B D E R t.size (L R)

end Lax610153.Atlas
end

-- Lax610153.Orders
section
namespace Lax610153.Orders

open Lax610153.Definitions Lax610153.Extensions Lax610153.Patterns

open Lax610153.Groups Lax610153.Sectors Lax610153.Mixed

open scoped Classical

def labelsOf (L : Labels) : Set (Option ℕ) :=
  {n | ∃ d, n = horizontal L d ∨ n = vertical L d}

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

-- Lax610153.Shapes
section
namespace Lax610153.Shapes

open Lax610153.Definitions Lax610153.Groups Lax610153.Sectors Lax610153.Patterns

open Lax610153.Mixed Lax610153.Regions

def rel (o : ℝ) (a : Bool) (x : ℝ) : ℝ := if a then x - o else o - x

def chart (o : Point) (a : Dir) (p : Point) : Point :=
  (rel o.1 a.1 p.1, rel o.2 a.2 p.2)

def band (l r : Point) : Region :=
  {p | 0 ≤ p.1 ∧ 0 ≤ p.2 ∧ p.1 ≤ r.1 ∧ p.2 ≤ r.2 ∧
    ((l.1 < r.1 ∧ l.1 ≤ p.1) ∨ (l.2 < r.2 ∧ l.2 ≤ p.2))}

def anchored (r : Point) : Region := Set.Icc 0 r.1 ×ˢ Set.Icc 0 r.2

def slab (v : Bool) (l r b t : ℝ) : Region :=
  {p | coord p v ∈ Set.Icc l r ∧ coord p (!v) ∈ Set.Icc b t}

def contactsOf (C : Set Cell) (L : Cell → Labels) : Set Point :=
  {p | ∃ R ∈ C, ∃ d, MixedAt (L R) d ∧ p = corner R d}

end Lax610153.Shapes
end

-- Lax610153.ChainShapes
section
namespace Lax610153.ChainShapes

open Lax610153.Definitions Lax610153.Groups Lax610153.Sectors Lax610153.Patterns

open Lax610153.Mixed Lax610153.Regions Lax610153.Shapes Lax610153.Panels

open Lax610153.Extensions Lax610153.Orders Lax610153.Arms

def CrossSection (C : Set Cell) (v : Bool) (l r : ℝ) : Prop :=
  ∀ R ∈ C, (normalAxis R v).lo = l ∧ (normalAxis R v).hi = r

structure Straight (C : Set Cell) (L : Cell → Labels) (v : Bool) (l r b t : ℝ) : Prop where
  width : l < r
  height : b < t
  section_eq : CrossSection C v l r
  ends : IsLeast ((fun z => coord z (!v)) '' contactsOf C L) b ∧ IsGreatest ((fun z => coord z (!v)) '' contactsOf C L) t
  region : area C = slab v l r b t

structure Bent (C : Set Cell) (L : Cell → Labels) (o : Point) (a : Dir)
    (l r : Point) : Prop where
  positive : 0 ≤ l.1 ∧ 0 ≤ l.2
  outer : 0 < r.1 ∧ 0 < r.2
  proper : l < r
  least : IsLeast (chart o a '' contactsOf C L) l
  greatest : IsGreatest (chart o a '' contactsOf C L) r
  ordered : ∀ x ∈ contactsOf C L, ∀ y ∈ contactsOf C L,
    chart o a x ≤ chart o a y ∨ chart o a y ≤ chart o a x
  region : ∀ z, z ∈ area C ↔ chart o a z ∈ band l r
  exact_image : chart o a '' area C = closure (anchored r \ anchored l)

end Lax610153.ChainShapes
end

-- Lax610153.Sweeps
section
namespace Lax610153.Sweeps

open Lax610153.Definitions Lax610153.Shapes Lax610153.Patterns

open Lax610153.Extensions Lax610153.Arms Lax610153.Panels Lax610153.Groups

def pair (v : Bool) (x y : ℝ) : Point := if v then (x,y) else (y,x)

def stick (v : Bool) (x h : ℝ) : Region := pair v x '' Set.Ioc 0 h

def clip (l r x : ℝ) := max l (min x r)

def window (l r : Point) (f : ℝ ≃o ℝ) (t : ℝ) : Point :=
  (clip l.1 r.1 t, clip l.2 r.2 (f t))

def face (q : Point) (v : Bool) : Region :=
  {z | coord z v = coord q v ∧ coord z (!v) ∈ Set.Icc 0 (coord q (!v))}

def cut (l r q : Point) : Region :=
  interior (band l r) ∩ (face q true ∪ face q false)

def event (f : ℝ ≃o ℝ) (v : Bool) (x : ℝ) : ℝ := if v then x else f.symm x

def passes (f : ℝ ≃o ℝ) (v : Bool) (x h : ℝ) : Prop :=
  if v then h < f x else f h < x

def sideOf (w : Stroke) := w.tip.rod.bar.vertical

def carried (M : Set Rod) (E : Set Stroke) (C : Set Cell) : Set Stroke :=
  {w ∈ E | w.tip.rod ∉ M ∧ ∃ x, AtBase M w.tip.rod x ∧ supported w.tip x (area C)}

end Lax610153.Sweeps
end

-- Lax610153.Transfer
section
namespace Lax610153.Transfer

open Lax610153.Extensions Lax610153.Ports Lax610153.Groups Lax610153.Banks

open scoped Classical

abbrev Entry := Set Cell × Rod

def entries (U : Set (Set Cell)) (P : Set Cell → Set Rod) : Set Entry :=
  {z | z.1 ∈ U ∧ z.2 ∈ P z.1}

noncomputable def physical (z : Entry) : Rod × Bool :=
  (z.2, decide (∀ R ∈ z.1, positive z.2 R))

open Lax610153.Panels Lax610153.Arms

end Lax610153.Transfer
end

-- Lax610153.Schedules
section
namespace Lax610153.Schedules

open Lax610153.Definitions Lax610153.Shapes Lax610153.Groups Lax610153.Sectors

open Lax610153.Extensions Lax610153.Sweeps Lax610153.Patterns Lax610153.Panels

open Lax610153.Arms Lax610153.Ports Lax610153.Transfer

def baseCoord (o : Point) (a : Dir) (w : Stroke) :=
  rel (coord o (sideOf w)) (sign a (sideOf w)) w.tip.rod.bar.level

def tipHeight (o : Point) (a : Dir) (w : Stroke) :=
  rel (coord o (!sideOf w)) (sign a (!sideOf w)) (tipCoord w.tip)

def clock (o : Point) (a : Dir) (f : ℝ ≃o ℝ) (i : Rod) (x : ℝ) :=
  let v := !i.bar.vertical
  event f v (rel (coord o v) (sign a v) x)

def formulas (f : ℝ → ℝ) : Prop :=
  ∃ S : Finset (ℝ × ℝ), ∀ t, ∃ p ∈ S, p.1 ≠ 0 ∧ f t = p.1 * t + p.2

def piecewise (f : ℝ → ℝ) : Prop :=
  ∃ K : Finset ℝ, ∀ l r : ℝ, l < r → (∀ t ∈ Set.Ioo l r, t ∉ K) →
    ∃ m b : ℝ, m ≠ 0 ∧ ∀ x ∈ Set.Icc l r, f x = m * x + b

structure Clock (f : ℝ → ℝ) : Prop where
  bij : Function.Bijective f
  mono : StrictMono f ∨ StrictAnti f
  cont : Continuous f
  affine : formulas f

structure Schedule (M : Set Rod) (E : Set Stroke) (C : Set Cell) (P : Set Rod)
    (time : Stroke → ℝ) (read : Rod → ℝ → ℝ) (cuts : ℝ → Region) : Prop where
  clocks : ∀ i ∈ P, Clock (read i)
  distinct : Set.InjOn time (carried M E C)
  interior : ∀ t, cuts t ⊆ interior (area C)
  at_event : ∀ w ∈ E, w.tip.rod ∉ M → ∀ x, AtBase M w.tip.rod x →
    supported w.tip x (area C) → ∀ t,
      arm w.tip x ∩ cuts t = if t = time w then arm w.tip x else ∅
  reads : ∀ w ∈ carried M E C, ∀ i ∈ P, i.label = w.tip.rod.label →
    read i w.tip.rod.bar.level = time w

end Lax610153.Schedules
end

-- Lax610153.Pieces
section
namespace Lax610153.Pieces

open Lax610153.Definitions Lax610153.Spines Lax610153.Extensions

open Lax610153.Patterns Lax610153.Sweeps Lax610153.Shapes Lax610153.Sectors

def Covers (K : Region) (A : Finset Segment) : Prop :=
  (∀ z ∈ K, ∃ s ∈ A, z ∈ points s) ∧
  ∀ s ∈ A, ∀ t ∈ Set.Ioo s.lo s.hi, along s t ∈ K

def small (K : Region) : Prop := ∃ A : Finset Segment, A.card ≤ 2 ∧ Covers K A

def crossCut (v : Bool) (l r b t s : ℝ) : Region :=
  {z | coord z v ∈ Set.Ioo l r ∧ coord z (!v) = s ∧ s ∈ Set.Ioo b t}

def moving (o : Point) (a : Dir) (l r : Point) (f : ℝ ≃o ℝ) (t : ℝ) : Region :=
  chart o a ⁻¹' cut l r (window l r f t)

end Lax610153.Pieces
end

-- Lax610153.Copies
section
namespace Lax610153.Copies

open Lax610153.Transfer Lax610153.Schedules Lax610153.Groups

open Lax610153.Extensions Lax610153.Definitions Lax610153.Pieces

abbrev Copy := Entry × ℝ

def PartialMatching {α : Type} (R : α → α → Prop) : Prop :=
  (∀ x y z, R x y → R x z → y = z) ∧ (∀ x y z, R y x → R z x → y = z)

def position (x : Copy) : Set Cell × ℝ := (x.1.1,x.2)

structure Timed (M : Set Rod) (E : Set Stroke) (U : Set (Set Cell)) (P : Set Cell → Set Rod)
    (times : Set Cell → Stroke → ℝ) (read : Entry → ℝ → ℝ)
    (cuts : Set Cell → ℝ → Region) : Prop where
  schedule : ∀ C ∈ U, Schedule M E C (P C) (times C) (fun i => read (C,i)) (cuts C)
  pieces : ∀ C ∈ U, ∀ t, small (cuts C t)

end Lax610153.Copies
end

-- Lax610153.Provisional
section
namespace Lax610153.Provisional

open Lax610153.Definitions Lax610153.Groups Lax610153.Panels Lax610153.Sectors

open Lax610153.Shapes Lax610153.ChainShapes Lax610153.Spines Lax610153.Extensions

open Lax610153.Schedules Lax610153.Sweeps Lax610153.Pieces Lax610153.Mixed

open Lax610153.Combs Lax610153.Copies Lax610153.Transfer Lax610153.PanelLemma

open Lax610153.Orders Lax610153.Patterns Lax610153.Atlas Lax610153.Regions

def Realizes (M : Set Rod) (E : Set Stroke) (C : Set Cell) (L : Cell → Labels)
    (time : Stroke → ℝ) (read : Rod → ℝ → ℝ) (cuts : ℝ → Region) : Prop :=
  (∃ R, C = {R} ∧ carried M E C = ∅ ∧ cuts = crossCut true R.x.lo R.x.hi R.y.lo R.y.hi) ∨
  (∃ v l r b t, Straight C L v l r b t ∧ time = (fun w => w.tip.rod.bar.level) ∧
    read = (fun _ => id) ∧ cuts = crossCut v l r b t) ∨
  (∃ o a l r, ∃ f : ℝ ≃o ℝ, Bent C L o a l r ∧ 0 < l.1 ∧ 0 < l.2 ∧
    (∀ R ∈ C, ∀ v x, axisOf M (labelsOf (L R)) v x → x = coord o v) ∧
    formulas f ∧ piecewise f ∧ (∀ w ∈ carried M E C,
      passes f (sideOf w) (baseCoord o a w) (tipHeight o a w)) ∧
    time = (fun w => event f (sideOf w) (baseCoord o a w)) ∧
    read = clock o a f ∧ cuts = moving o a l r f)

end Lax610153.Provisional
end

-- Lax610153.Transport
section
namespace Lax610153.Transport
end Lax610153.Transport
end

-- Lax610153.Slices
section
namespace Lax610153.Slices

open Lax610153.Definitions Lax610153.Extensions Lax610153.Sectors

open Lax610153.Arms Lax610153.Shapes Lax610153.Patterns Lax610153.Sweeps

open Lax610153.Schedules Lax610153.Pieces

inductive Motion
| flat (v : Bool) (l r b t : ℝ)
| bent (o : Point) (a : Dir) (l r : Point) (f : ℝ ≃o ℝ)

namespace Motion

def valid : Motion → Prop
| flat _ l r b t => l < r ∧ b ≤ t
| bent _ _ l r f => l ≤ r ∧ 0 < l.1 ∧ 0 < l.2 ∧ formulas f

noncomputable def region : Motion → Region
| flat v l r b t => if b < t then slab v l r b t else ∅
| bent o a l r _ => chart o a ⁻¹' band l r

noncomputable def time : Motion → Stroke → ℝ
| flat _ _ _ _ _, w => w.tip.rod.bar.level
| bent o a _ _ f, w => event f (sideOf w) (baseCoord o a w)

noncomputable def readPort : Motion → Rod → ℝ → ℝ
| flat _ _ _ _ _ => fun _ => id
| bent o a _ _ f => clock o a f

noncomputable def cutAt : Motion → ℝ → Region
| flat v l r b t => crossCut v l r b t
| bent o a l r f => moving o a l r f

def fits : Motion → Stroke → ℝ → Prop
| flat v l r b t, w, x => sideOf w = !v ∧ b < t ∧ arm w.tip x ⊆ interior (slab v l r b t)
| bent o a l r f, w, x =>
  x = coord o (!sideOf w) ∧ w.tip.high = sign a (!sideOf w) ∧
  baseCoord o a w ∈ Set.Ioo (coord l (sideOf w)) (coord r (sideOf w)) ∧
  0 < tipHeight o a w ∧ tipHeight o a w < coord r (!sideOf w) ∧
  chart o a '' arm w.tip x = stick (sideOf w) (baseCoord o a w) (tipHeight o a w) ∧
  passes f (sideOf w) (baseCoord o a w) (tipHeight o a w)

end Motion

end Lax610153.Slices
end

-- Lax610153.Predecessor
section
namespace Lax610153.Predecessor

open Lax610153.Definitions Lax610153.Ranking Lax610153.Spines

open Lax610153.Regions Lax610153.Extensions Lax610153.Lines

open Lax610153.Shapes Lax610153.ChainShapes

open Lax610153.Tiling Lax610153.Mixed Lax610153.Rotate Lax610153.Sectors Lax610153.Groups Lax610153.Patterns Lax610153.Atlas Lax610153.Orders Lax610153.Panels Lax610153.Banks Lax610153.Arms Lax610153.Fragments Lax610153.Ports Lax610153.PanelLemma Lax610153.Combs

open Lax610153.Sweeps Lax610153.Schedules Lax610153.Transfer

open Lax610153.Pieces

open Lax610153.Copies Lax610153.Provisional

open Lax610153.Transport

open Lax610153.Slices

structure Source (B : Cell) where
  D : Set Rod
  M : Set Rod
  E : Set Stroke
  F : Finset Cell
  L : Cell → Labels
  U : Set (Set Cell)
  P : Set Cell → Set Rod
  m : Set Cell → Motion
  plan : Plan B D M E F L
  finite : U.Finite
  inside : ∀ C ∈ U, area C ⊆ boxSet B
  cover : ∀ p ∈ boxSet B, ∃ C ∈ U, p ∈ area C
  apart : U.PairwiseDisjoint (fun C => interior (area C))
  clear : ∀ C ∈ U, Disjoint (interior (area C)) (drawing M)
  portCount : ∀ C ∈ U, (P C).Finite ∧ (P C).ncard ≤ 2
  portData : ∀ C ∈ U, ∀ i ∈ P C, i ∈ M ∧ ∃ l r, l < r ∧ port C i = Set.Icc l r
  separate : ∀ z y, z ∈ entries U P → y ∈ entries U P → physical z = physical y →
    z ≠ y → Disjoint (interior (port z.1 z.2)) (interior (port y.1 y.2))
  bases : ∀ w ∈ E, w.tip.rod ∉ M → ∀ x, AtBase M w.tip.rod x →
    ∀ C ∈ U, supported w.tip x (area C) →
      ∃ i ∈ P C, i.label = w.tip.rod.label ∧ w.tip.rod.bar.level ∈ interior (port C i) ∧
        physical (C,i) = (i,w.tip.high)
  timed : Timed M E U P (fun C => (m C).time) (fun z => (m z.1).readPort z.2)
    (fun C => (m C).cutAt)
  valid : ∀ C ∈ U, (m C).valid
  region : ∀ C ∈ U, (m C).region = area C
  fits : ∀ C ∈ U, ∀ w ∈ E, w.tip.rod ∉ M → ∀ x, AtBase M w.tip.rod x →
    supported w.tip x (area C) → (m C).fits w x

noncomputable def priorReading {B : Cell} (A : Source B) (z : Entry) :=
  (A.m z.1).readPort z.2

end Lax610153.Predecessor
end

-- Lax610153.Subdivision
section
namespace Lax610153.Subdivision

open Lax610153.Predecessor

open Lax610153.Definitions Lax610153.Ranking Lax610153.Spines

open Lax610153.Regions Lax610153.Extensions Lax610153.Lines

open Lax610153.Shapes Lax610153.ChainShapes

open Lax610153.Tiling Lax610153.Mixed Lax610153.Rotate Lax610153.Sectors Lax610153.Groups Lax610153.Patterns Lax610153.Atlas Lax610153.Orders Lax610153.Panels Lax610153.Banks Lax610153.Arms Lax610153.Fragments Lax610153.Ports Lax610153.PanelLemma Lax610153.Combs

open Lax610153.Sweeps Lax610153.Schedules Lax610153.Transfer

open Lax610153.Pieces

open Lax610153.Copies Lax610153.Provisional

open Lax610153.Transport

open Lax610153.Slices

structure Layout (B : Cell) where
  D : Set Rod
  M : Set Rod
  E : Set Stroke
  F : Finset Cell
  L : Cell → Labels
  U : Set (Set Cell)
  P : Set Cell → Set Rod
  m : Set Cell → Motion
  plan : Plan B D M E F L
  til : PanelTiling B D M E F U P
  timed : Timed M E U P (fun C => (m C).time) (fun z => (m z.1).readPort z.2)
    (fun C => (m C).cutAt)
  valid : ∀ C ∈ U, (m C).valid
  region : ∀ C ∈ U, (m C).region = area C
  fits : ∀ C ∈ U, ∀ w ∈ E, w.tip.rod ∉ M → ∀ x, AtBase M w.tip.rod x →
    supported w.tip x (area C) → (m C).fits w x
  realizes : ∀ C ∈ U, Realizes M E C L (m C).time (m C).readPort (m C).cutAt

variable {B : Cell}

end Lax610153.Subdivision
end

-- Lax610153.Children
section
namespace Lax610153.Children
end Lax610153.Children
end

-- Lax610153.Refinement
section
namespace Lax610153.Refinement
end Lax610153.Refinement
end

-- Lax610153.TimeRanges
section
namespace Lax610153.TimeRanges

open Lax610153.Definitions Lax610153.Ranking Lax610153.Spines

open Lax610153.Regions Lax610153.Extensions Lax610153.Lines

open Lax610153.Shapes Lax610153.ChainShapes

open Lax610153.Tiling Lax610153.Mixed Lax610153.Rotate Lax610153.Sectors Lax610153.Groups Lax610153.Patterns Lax610153.Atlas Lax610153.Orders Lax610153.Panels Lax610153.Banks Lax610153.Arms Lax610153.Fragments Lax610153.Ports Lax610153.PanelLemma Lax610153.Combs

open Lax610153.Sweeps Lax610153.Schedules Lax610153.Transfer

open Lax610153.Pieces

open Lax610153.Copies Lax610153.Provisional

open Lax610153.Transport

open Lax610153.Slices

open Lax610153.Subdivision

open Lax610153.Predecessor Lax610153.Children Lax610153.Refinement

abbrev Tick := (Set Cell × ℝ) × Bool

structure Ranges where
  lo : Set Cell → ℝ
  hi : Set Cell → ℝ
  index : Entry → Bool

def inside (R : Ranges) (x : Copy) : Prop := x.2 ∈ Set.Ioo (R.lo x.1.1) (R.hi x.1.1)

def stamp (R : Ranges) (x : Copy) : Tick :=
  (Lax610153.Copies.position x, R.index x.1)

structure Within (U : Set (Set Cell)) (P : Set Cell → Set Rod)
    (W : Set Cell → Set Stroke) (m : Set Cell → Motion)
    (span : Entry → Set ℝ) (R : Ranges) : Prop where
  range : ∀ C ∈ U, R.lo C < R.hi C
  events : ∀ C ∈ U, ∀ w ∈ W C, (m C).time w ∈ Set.Ioo (R.lo C) (R.hi C)
  readings : ∀ z ∈ entries U P, ∀ t ∈ span z, inside R (z,(m z.1).readPort z.2 t)
  tails : ∀ C ∈ U, ∀ t ∉ Set.Ioo (R.lo C) (R.hi C), (m C).cutAt t = ∅
  injective : ∀ C ∈ U, Set.InjOn (fun i => R.index (C,i)) (P C)

variable {B : Cell} {A : Source B} {N : Layout B}

end Lax610153.TimeRanges
end

-- Lax610153.Update
section
namespace Lax610153.Update
end Lax610153.Update
end

-- Lax610153.Walks
section
namespace Lax610153.Walks

open Lax610153.Groups Lax610153.Transfer Lax610153.Copies Lax610153.TimeRanges

open Lax610153.Predecessor Lax610153.Subdivision Lax610153.Refinement

abbrev System := Tick → Tick → Prop

def other (x : Tick) : Tick := (x.1,!x.2)

structure Paired (P : System) : Prop where
  reverse : ∀ x y, P x y → P y x
  matching : PartialMatching P
  different : ∀ x, ¬P x x

def journey (P : System) : ℕ → Tick → Tick → Prop
  | 0, x, y => x = y
  | n + 1, x, y => ∃ z, P x (other z) ∧ journey P n z y

def moved (F P : System) (a b : Tick) : Prop :=
  ∃ x y, F x a ∧ F y b ∧ P x y

def joined (F P E : System) (a b : Tick) : Prop :=
  moved F P a b ∨ E a b ∨ E b a

variable {B : Cell} {A : Source B} {N : Layout B}

end Lax610153.Walks
end

-- Lax610153.Required
section
namespace Lax610153.Required
end Lax610153.Required
end

-- Lax610153.Intervals
section
namespace Lax610153.Intervals

open Lax610153.Groups Lax610153.Ports Lax610153.Transfer Lax610153.Copies

open Lax610153.TimeRanges Lax610153.Predecessor Lax610153.Subdivision

open Lax610153.Refinement Lax610153.Schedules Lax610153.Transport

variable {B : Cell}

structure Arc where
  pos : Entry
  neg : Entry
  span : Set ℝ

def interval (W : Set ℝ) : Prop := ∃ l r, l ≤ r ∧ W = Set.Icc l r

structure ValidArc (A : Source B) (e : Arc) : Prop where
  hi : e.pos ∈ entries A.U A.P
  lo : e.neg ∈ entries A.U A.P
  axis : e.pos.2 = e.neg.2
  high : (physical e.pos).2 = true
  low : (physical e.neg).2 = false
  closed : interval e.span
  sub : e.span ⊆ interior (port e.pos.1 e.pos.2) ∩ interior (port e.neg.1 e.neg.2)

noncomputable def readAt (A : Source B) (R : Ranges) (i : Entry) (x : ℝ) : Tick :=
  stamp R (i,priorReading A i x)

def directed (A : Source B) (R : Ranges) (D : Set Arc) (a b : Tick) : Prop :=
  ∃ e ∈ D, ∃ x ∈ e.span, readAt A R e.pos x = a ∧ readAt A R e.neg x = b

structure Presentation (A : Source B) (R : Ranges) (P : Walks.System) (D : Set Arc) : Prop where
  finite : D.Finite
  valid : ∀ e ∈ D, ValidArc A e
  apart : ∀ e ∈ D, ∀ f ∈ D, e.pos.2 = f.pos.2 → e ≠ f → Disjoint e.span f.span
  graph : ∀ a b, P a b ↔ directed A R D a b ∨ directed A R D b a

variable {A : Source B} {N : Layout B}

end Lax610153.Intervals
end

-- Lax610153.Orientation
section
namespace Lax610153.Orientation

open Lax610153.Groups Lax610153.Extensions Lax610153.Patterns Lax610153.Transfer

open Lax610153.Slices Lax610153.TimeRanges Lax610153.Predecessor Lax610153.Walks

def sameCopy (x y : Tick) := x.1.1 = y.1.1 ∧ x.2 = y.2

def follows (P : Walks.System) (n : ℕ) (a : ℕ → Tick) : Prop :=
  ∀ i < n, P (a i) (other (a (i+1)))

def increasingReturns (P : Walks.System) : Prop :=
  ∀ (n : ℕ) (a b : ℕ → Tick), follows P n a → follows P n b →
    (∀ i ≤ n, sameCopy (a i) (b i)) → sameCopy (a 0) (a n) →
    ((a 0).1.2 < (b 0).1.2 ↔ (a n).1.2 < (b n).1.2)

end Lax610153.Orientation
end

-- Lax610153.Availability
section
namespace Lax610153.Availability

open Lax610153.TimeRanges Lax610153.Walks Lax610153.Orientation

open scoped Classical

abbrev Systems (m : ℕ) := Fin m → Walks.System

abbrev ListOfWalks (m : ℕ) := Fin m → Tick → ℕ → Prop

variable {m : ℕ}

def invariant (b : ℕ) (X : ListOfWalks m) : Prop :=
  ∀ (a : Tick) (n : ℕ) (W : Finset (Fin m)), W.Nonempty →
    (∀ v ∈ W, X v a n) → n < b ^ (m - W.card)

def newAt (E : Walks.System) (a : ℕ → Tick) (i : ℕ) : Prop :=
  E (a i) (other (a (i+1))) ∨ E (other (a (i+1))) (a i)

end Lax610153.Availability
end

-- Lax610153.Deletions
section
namespace Lax610153.Deletions

open Lax610153.TimeRanges Lax610153.Walks Lax610153.Availability

open Lax610153.Extensions Lax610153.Predecessor Lax610153.Required Lax610153.Groups

open scoped Classical

variable {m s : ℕ} {α : Type} [LinearOrder α]

/-- Tests supplied by word windows and blocks of a return. The latter
may depend on the priorities chosen in the former. -/
structure Tests (m s : ℕ) (α : Type) where
  present : Fin m → Tick → Tick → Bool × Bool → Prop
  word : Fin m → Tick → Tick → Bool × Bool → Fin (s+1) → α
  moving : Fin m → Equiv.Perm α → Tick → Tick → Prop
  index : Fin m → Equiv.Perm α → Tick → Tick → ℤ

structure Choice (m s : ℕ) (α : Type) where
  priority : Fin m → Equiv.Perm α
  shift : Fin m → Fin s

def marked (D : Tests m s α) (c : Choice m s α) (v : Fin m) (x y : Tick) : Prop :=
  ∃ d : Bool × Bool, (D.present v x y d ∧ Function.Injective (D.word v x y d)) ∧
    ∀ k, c.priority v (D.word v x y d (if d.2 then Fin.last s else 0)) ≤
      c.priority v (D.word v x y d k)

def crossing (D : Tests m s α) (c : Choice m s α) (v : Fin m) (x y : Tick) : Prop :=
  D.moving v (c.priority v) x y ∧
    (D.index v (c.priority v) x y - ((c.shift v).val : ℤ)) / (s : ℤ) ≠
    (D.index v (c.priority v) x y + 1 - ((c.shift v).val : ℤ)) / (s : ℤ)

def accept (winner : Tick → Fin m) (D : Tests m s α) (c : Choice m s α)
    (v : Fin m) (x y : Tick) : Prop :=
  winner (other x) ≠ v ∧ winner (other y) ≠ v ∧ ¬marked D c v x y ∧ ¬crossing D c v x y

def inserted (F E : Walks.System) (U : Systems m) (winner : Tick → Fin m)
    (D : Tests m s α) (c : Choice m s α) : Systems m :=
  fun v => joined F (U v) (fun x y => E x y ∧ accept winner D c v x y)

end Lax610153.Deletions
end

-- Lax610153.Versions
section
namespace Lax610153.Versions

open Lax610153.Groups Lax610153.Ports Lax610153.Sweeps Lax610153.Spines

open Lax610153.Combs Lax610153.Copies Lax610153.Transfer Lax610153.Extensions

open Lax610153.TimeRanges Lax610153.Walks Lax610153.Orientation Lax610153.Predecessor

open Lax610153.Intervals Lax610153.Availability Lax610153.Deletions Lax610153.Required

open Lax610153.Refinement Lax610153.Subdivision Lax610153.Update

variable {B : Cell} {m s : ℕ}

def base (s : ℕ) := 20 * s^3

structure Record (A : Source B) (m s : ℕ) where
  R : Ranges
  P : Walks.System
  D : Set Arc
  U : Systems m
  X : ListOfWalks m
  range : Within A.U A.P (carried A.M A.E) A.m (fun z => port z.1 z.2) R
  pairs : Paired P
  table : Presentation A R P D
  returns : increasingReturns P
  version : ∀ v, Paired (U v)
  sub : ∀ v a b, U v a b → P a b
  real : ∀ v a n, X v a n → ∃ y, journey (U v) n a y
  single : ∀ v a b, U v a b → X v a 1
  bound : invariant (base s) X

variable {A T : Source B} {N : Layout B} {ι α : Type}

end Lax610153.Versions
end

-- Lax610153.ReturnComponents
section
namespace Lax610153.ReturnComponents

def component (h : ℝ ≃o ℝ) (z : ℝ) : Set ℝ :=
  {x | ∀ y ∈ Set.Icc (min z x) (max z x), h y ≠ y}

end Lax610153.ReturnComponents
end

-- Lax610153.Returns
section
namespace Lax610153.Returns

abbrev component := Lax610153.ReturnComponents.component

structure Orbit (h : ℝ ≃o ℝ) (z : ℝ) (I : ℤ → Set ℝ) : Prop where
  intervals : ∀ i, (I i).Nonempty ∧ (I i).OrdConnected
  apart : ∀ i j, i ≠ j → Disjoint (I i) (I j)
  whole : ∀ x, x ∈ component h z ↔ ∃ i, x ∈ I i
  next : ∀ i, h '' I i = I (i+1)
  ends : ∃ f : ℤ → ℝ, f 0 = z ∧ (∀ i, f (i+1) = h (f i)) ∧
    ((StrictMono f ∧ ∀ i, I i = Set.Ico (f i) (f (i+1))) ∨
     (StrictAnti f ∧ ∀ i, I i = Set.Ioc (f (i+1)) (f i)))

structure Numbering (h : ℝ ≃o ℝ) (n : ℝ → ℤ) : Prop where
  next : ∀ x, h x ≠ x → n (h x) = n x + 1
  intervals : ∀ z, h z ≠ z → ∃ u ∈ component h z, ∃ I, Orbit h u I ∧
    ∀ x ∈ component h z, ∀ i, x ∈ I i ↔ n x = i

def block (h : ℝ ≃o ℝ) (n : ℝ → ℤ) (s : ℕ) (r : Fin s) (x : ℝ) : Set ℝ :=
  if h x = x then {x} else
    {y ∈ component h x | (n y - r.val) / (s : ℤ) = (n x - r.val) / (s : ℤ)}

end Lax610153.Returns
end

-- Lax610153.Trimming
section
namespace Lax610153.Trimming

open Lax610153.Returns

variable {s : ℕ}

def whole (h : ℝ ≃o ℝ) (n : ℝ → ℤ) (r : Fin s) (I : Set ℝ) : Set ℝ :=
  {x | block h n s r x ⊆ I ∩ h '' I}

end Lax610153.Trimming
end

-- Lax610153.Paths
section
namespace Lax610153.Paths

open Lax610153.Groups Lax610153.TimeRanges Lax610153.Walks Lax610153.Orientation

def stop (P : Walks.System) (x : Tick) := ∀ y, ¬P x y

def complete (P : Walks.System) (n : ℕ) (a : ℕ → Tick) :=
  follows P n a ∧ stop P (other (a 0)) ∧ stop P (a n)

def flipPath (n : ℕ) (a : ℕ → Tick) (i : ℕ) := other (a (n-i))

def spelling (n : ℕ) (a : ℕ → Tick) : Fin (n+1) → Set Cell × Bool :=
  fun i => ((a i.val).1.1,(a i.val).2)

end Lax610153.Paths
end

-- Lax610153.Bands
section
namespace Lax610153.Bands

open Lax610153.TimeRanges Lax610153.Orientation Lax610153.Walks Lax610153.Groups

open Lax610153.Paths Lax610153.Predecessor Lax610153.Versions

def time (x : Tick) := x.1.2

def states {B : Cell} {A : Source B} {m s : ℕ} (r : Record A m s) :=
  {x : Tick | x.1.1 ∈ A.U ∧ time x ∈ Set.Icc (r.R.lo x.1.1) (r.R.hi x.1.1)}

structure Band (I : Set Tick) : Prop where
  nonempty : I.Nonempty
  fixed : ∀ x ∈ I, ∀ y ∈ I, sameCopy x y
  between : ∀ x ∈ I, ∀ y ∈ I, ∀ z, sameCopy x z → time x ≤ time z → time z ≤ time y → z ∈ I

end Lax610153.Bands
end

-- Lax610153.Strips
section
namespace Lax610153.Strips

open Lax610153.TimeRanges Lax610153.Orientation Lax610153.Walks Lax610153.Groups

open Lax610153.Paths Lax610153.Bands Lax610153.Schedules

noncomputable def chosen (n : ℕ) (a : ℕ → Tick) : Prop :=
  WellOrderingRel (spelling n a) (spelling n (flipPath n a))

structure Strip where
  start : Set Tick
  len : ℕ
  route : Tick → ℕ → Tick

def row (u : Strip) (i : ℕ) := (fun x => u.route x i) '' u.start

structure Path (P : Walks.System) (u : Strip) : Prop where
  beginAt : ∀ x ∈ u.start, u.route x 0 = x
  trace : ∀ x ∈ u.start, complete P u.len (u.route x)
  orient : ∀ x ∈ u.start, chosen u.len (u.route x)
  interval : ∀ i ≤ u.len, Band (row u i)
  transport : ∀ i ≤ u.len, ∃ c, Clock c ∧ ∀ x ∈ u.start, time (u.route x i) = c (time x)

def lies (u : Strip) (i : ℕ) (z : Tick) := ∃ x ∈ u.start, (u.route x i).1 = z.1

def locations (U : Set Strip) := {p : Strip × ℕ | p.1 ∈ U ∧ p.2 ≤ p.1.len}

structure Tiling (D : Set Tick) (P : Walks.System) (U : Set Strip) : Prop where
  finite : U.Finite
  valid : ∀ u ∈ U, Path P u
  inside : ∀ u ∈ U, ∀ i ≤ u.len, row u i ⊆ D
  rows : ∀ z ∈ D, ∃! p : Strip × ℕ, p ∈ locations U ∧ lies p.1 p.2 z
  countable : (locations U).Finite

end Lax610153.Strips
end

-- Lax610153.Traversals
section
namespace Lax610153.Traversals

open Lax610153.TimeRanges Lax610153.Walks

abbrev Edge := Tick × Tick

def rev (a : Edge) : Edge := (a.2,a.1)

def old (P E : Walks.System) : Walks.System := fun x y => P x y ∧ ¬E x y

def jump (P E : Walks.System) (a b : Edge) :=
  E a.1 a.2 ∧ E b.1 b.2 ∧ ∃ k, journey (old P E) k (other a.2) b.1

end Lax610153.Traversals
end

-- Lax610153.ItineraryWindows
section
namespace Lax610153.ItineraryWindows

open Lax610153.TimeRanges Lax610153.Walks Lax610153.Orientation Lax610153.Paths

open Lax610153.Bands Lax610153.Schedules

open scoped Classical

noncomputable def mate (P : Walks.System) (x : Tick) :=
  if h : ∃ y, P x y then h.choose else x

noncomputable def turn (P : Walks.System) (x : Tick) := other (mate P x)

noncomputable def route (P : Walks.System) (x : Tick) (i : ℕ) := (turn P)^[i] x

structure LocalMap (I : Set Tick) (f : Tick → Tick) : Prop where
  fixed : ∀ x ∈ I, ∀ y ∈ I, sameCopy (f x) (f y)
  read : ∃ c, Clock c ∧ ∀ x ∈ I, time (f x) = c (time x)

end Lax610153.ItineraryWindows
end

-- Lax610153.Readings
section
namespace Lax610153.Readings

open Lax610153.TimeRanges Lax610153.Walks Lax610153.Orientation

open Lax610153.Paths Lax610153.Bands Lax610153.ItineraryWindows Lax610153.Traversals

open scoped Classical

variable {α : Type}

noncomputable def hop (R : Edge → Edge → Prop) (a : Option Edge) : Option Edge :=
  a.bind fun x => if h : ∃ y, R x y then some h.choose else none

noncomputable def offset (R : Edge → Edge → Prop) (a : Edge) (i : ℤ) : Option Edge :=
  if 0 ≤ i then (hop R)^[i.toNat] (some a)
  else (hop (Function.swap R))^[(-i).toNat] (some a)

def chain (R : Edge → Edge → Prop) (a : ℤ → Edge) (l u : ℤ) :=
  ∀ i : ℤ, l ≤ i → i < u → R (a i) (a (i+1))

noncomputable def readWord (s : ℕ) (R : Edge → Edge → Prop) (name : Edge → α)
    (a : Edge) (t : ℤ) : Fin (6*s+1) → Option α :=
  fun i => (offset R a (t + (i.val : ℤ) - 3*s)).map name

def full (s : ℕ) (R : Edge → Edge → Prop) (a : Edge) (t : ℤ) : Prop :=
  ∀ i ∈ Set.Icc (t - 3*s) (t + 4*s), ∃ x, offset R a i = some x

def windowStart (s : ℕ) (late : Bool) : ℤ := if late then -(s : ℤ) else 0

def oriented (e : Edge) (d : Bool) := if d then rev e else e

end Lax610153.Readings
end

-- Lax610153.WindowTests
section
namespace Lax610153.WindowTests

open Lax610153.Traversals Lax610153.Readings Lax610153.TimeRanges

open Lax610153.Availability Lax610153.Deletions Lax610153.Walks

variable {α : Type} [Fintype α] {s m : ℕ}

abbrev Alphabet (s : ℕ) (α : Type) [Fintype α] :=
  Fin (Fintype.card (Fin (6*s+1) → Option α))

noncomputable def number (s : ℕ) (α : Type) [Fintype α] :=
  Fintype.equivFin (Fin (6*s+1) → Option α)

def kept (E : Walks.System) (w : Tick → Fin m) (v : Fin m) (x y : Tick) :=
  E x y ∧ w (other x) ≠ v ∧ w (other y) ≠ v

def prior (F E : Walks.System) (U : Systems m) (w : Tick → Fin m) (v : Fin m) :=
  joined F (U v) (kept E w v)

def newly (E : Walks.System) (w : Tick → Fin m) (v : Fin m) (x y : Tick) :=
  kept E w v x y ∨ kept E w v y x

def readings (F E : Walks.System) (U : Systems m) (w : Tick → Fin m) (v : Fin m) :=
  jump (prior F E U w v) (newly E w v)

noncomputable def checked (s : ℕ) (R : Fin m → Edge → Edge → Prop)
    (name : Fin m → Edge → α) (ret : Fin m → Edge → Option ℤ) :
    Tests m s (Alphabet s α) where
  present v x y d := full s (R v) (oriented (x,y) d.1) (windowStart s d.2)
  word v x y d k := number s α (readWord s (R v) (name v)
    (oriented (x,y) d.1) (windowStart s d.2 + k.val))
  moving v _ x y := (ret v (x,y)).isSome
  index v _ x y := (ret v (x,y)).getD 0

end Lax610153.WindowTests
end

-- Lax610153.ReturnTests
section
namespace Lax610153.ReturnTests

open Lax610153.TimeRanges Lax610153.Walks Lax610153.Paths Lax610153.Groups

open Lax610153.ItineraryWindows Lax610153.Readings Lax610153.Traversals

open Lax610153.Orientation Lax610153.Returns Lax610153.Schedules Lax610153.Bands

open Lax610153.WindowTests Lax610153.Availability

open scoped Classical

def afterEdge (e : Edge) := other e.2

def repetition {α : Type} (P E : Walks.System) (s : ℕ) (name : Edge → α)
    (y : Edge) (n : ℕ) (x : Edge) : Prop :=
  0 < n ∧ E y.1 y.2 ∧ E x.1 x.2 ∧ sameCopy (afterEdge x) (afterEdge y) ∧
    readWord s (jump P E) name x 0 = readWord s (jump P E) name y 0 ∧
    journey P n (afterEdge x) (afterEdge y)

def nearest {α : Type} (P E : Walks.System) (s : ℕ) (name : Edge → α)
    (y : Edge) (n : ℕ) (x : Edge) : Prop :=
  repetition P E s name y n x ∧
    ∀ k e, repetition P E s name y k e → n ≤ k

def realizes (P : Walks.System) (n : ℕ) (key : Fin (n+1) → Set Cell × Bool)
    (h : ℝ ≃o ℝ) (num : ℝ → ℤ) :=
  piecewise h ∧ Numbering h num ∧ ∀ a, follows P n a → spelling n a = key →
    h (time (a 0)) = time (a n)

noncomputable def phase (P : Walks.System) (n : ℕ) (key : Fin (n+1) → Set Cell × Bool) :
    (ℝ ≃o ℝ) × (ℝ → ℤ) :=
  if ex : ∃ u : (ℝ ≃o ℝ) × (ℝ → ℤ), realizes P n key u.1 u.2 then ex.choose
  else (OrderIso.refl ℝ, fun _ => 0)

noncomputable def sample (P : Walks.System) (n : ℕ) (x : Edge) :=
  phase P n (spelling n (route P (afterEdge x)))

noncomputable def testIndex {α : Type} (P E : Walks.System) (s : ℕ) (name : Edge → α)
    (y : Edge) : Option ℤ :=
  if ex : ∃ z : ℕ × Edge, nearest P E s name y z.1 z.2 then
    let z := ex.choose
    let u := sample P z.1 z.2
    let t := time (afterEdge z.2)
    if u.1 t = t then none else some (u.2 t)
  else none

noncomputable def actualTests {α : Type} [Fintype α] {m : ℕ} (s : ℕ)
    (F E : Walks.System) (U : Systems m) (w : Tick → Fin m) (name : Fin m → Edge → α) :=
  checked s (readings F E U w) name
    (fun v => testIndex (prior F E U w v) (newly E w v) s (name v))

end Lax610153.ReturnTests
end

-- Lax610153.StripPolicy
section
namespace Lax610153.StripPolicy
end Lax610153.StripPolicy
end

-- Lax610153.StripBounds
section
namespace Lax610153.StripBounds

open Lax610153.Groups Lax610153.Strips Lax610153.Versions Lax610153.Predecessor

open Lax610153.Walks Lax610153.Bands

variable {B : Cell} {m s : ℕ} {A : Source B}

noncomputable def chartSize (r : Record A m s) (z : ℕ) :=
  24 * (z + 2 * r.D.ncard) + 6 * A.U.ncard

end Lax610153.StripBounds
end

-- Lax610153.LocalStrips
section
namespace Lax610153.LocalStrips

open Lax610153.Groups Lax610153.Bands Lax610153.Walks Lax610153.Availability

open Lax610153.TimeRanges Lax610153.Deletions Lax610153.WindowTests

open Lax610153.ReturnTests Lax610153.StripPolicy Lax610153.StripBounds

open Lax610153.Traversals Lax610153.Versions Lax610153.Predecessor

variable {m s N k : ℕ} {B : Cell} {T : Source B} {α : Type} [LinearOrder α]

def unmarked (E : Walks.System) (D : Tests m s α) (c : Deletions.Choice m s α)
    (v : Fin m) : Walks.System :=
  fun x y => E x y ∧ ¬marked D c v x y

def formal (F E : Walks.System) (U : Systems m) (w : Tick → Fin m)
    (D : Tests m s α) (c : Deletions.Choice m s α) (v : Fin m) : Walks.System :=
  fun x y => moved F (U v) x y ∨ unmarked (newly E w v) D c v x y

end Lax610153.LocalStrips
end

-- Lax610153.ReturnBands
section
namespace Lax610153.ReturnBands

open Lax610153.Groups Lax610153.Bands Lax610153.Walks Lax610153.Orientation

open Lax610153.TimeRanges Lax610153.ItineraryWindows Lax610153.ReturnTests

open Lax610153.Trimming Lax610153.Returns Lax610153.Paths

structure Circuit (P : Walks.System) (I : Set Tick) (n : ℕ)
    (h : ℝ ≃o ℝ) (num : ℝ → ℤ) : Prop where
  band : Band I
  positive : 0 < n
  maps : ∀ i ≤ n, LocalMap I (fun x => route P x i)
  run : ∀ x ∈ I, follows P n (route P x)
  back : ∀ x ∈ I, sameCopy x (route P x n)
  numbering : Numbering h num
  read : ∀ x ∈ I, h (time x) = time (route P x n)
  common : ∀ x ∈ I, phase P n (spelling n (route P x)) = (h,num)

def trimmed {s : ℕ} (I : Set Tick) (h : ℝ ≃o ℝ) (num : ℝ → ℤ) (r : Fin s) :=
  I ∩ time ⁻¹' (whole h num r (time '' I))

end Lax610153.ReturnBands
end

-- Lax610153.PhaseNames
section
namespace Lax610153.PhaseNames

open Lax610153.Traversals Lax610153.Readings Lax610153.Walks

open Lax610153.TimeRanges Lax610153.ReturnTests

open scoped Classical

variable {α : Type}

def roll (f : ℤ → α) (d : ℤ) : ℤ → α := fun i => f (d+i)

def mirror (J : α → α) (f : ℤ → α) : ℤ → α := fun i => J (f (-i))

def smallPeriod (s : ℕ) (f : ℤ → α) :=
  ∃ p : ℤ, 0 < p ∧ p ≤ s ∧ Function.Periodic f p

structure Least (s : ℕ) (f : ℤ → α) (p : ℕ) : Prop where
  pos : 0 < p
  bound : p ≤ s
  periodic : Function.Periodic f (p:ℤ)
  minimal : ∀ d : ℤ, 0 < d → Function.Periodic f d → (p:ℤ) ≤ d

structure Occurs (R : Edge → Edge → Prop) (name : Edge → α) (s : ℕ)
    (f : ℤ → α) (b : ℤ → Edge) : Prop where
  small : smallPeriod s f
  steps : chain R b (-(10*(s:ℤ))) (10*s)
  reads : ∀ i : ℤ, -(10*(s:ℤ)) ≤ i → i ≤ 10*s → name (b i) = f i

def group (J : α → α) (f : ℤ → α) : Set (ℤ → α) :=
  {g | (∃ t, g = roll f t) ∨ ∃ t, g = roll (mirror J f) t}

def eligiblePhase (R : Edge → Edge → Prop) (name : Edge → α) (s : ℕ)
    (positive : α → Prop) : Set (ℤ → α) :=
  {f | positive (f 0) ∧ ∃ b, Occurs R name s f b}

noncomputable def pick (A : Set (ℤ → α)) (J : α → α) (f : ℤ → α) :=
  if existsPhase : (A ∩ group J f).Nonempty then existsPhase.choose else f

def selected (A : Set (ℤ → α)) (J : α → α) (f : ℤ → α) :=
  f ∈ A ∧ pick A J f = f

end Lax610153.PhaseNames
end

-- Lax610153.PhaseCharts
section
namespace Lax610153.PhaseCharts

open Lax610153.TimeRanges Lax610153.Traversals Lax610153.Readings Lax610153.Walks

open Lax610153.Orientation Lax610153.Paths Lax610153.ItineraryWindows

open Lax610153.ReturnTests Lax610153.Bands Lax610153.PhaseNames

open scoped Classical

variable {α : Type}

def bases (P E : Walks.System) (name : Edge → α) (s : ℕ) (f : ℤ → α) :=
  {x | ∃ b, Occurs (jump P E) name s f b ∧ afterEdge (b 0) = x}

def goodBank (E : Walks.System) (name : Edge → α) (a : α) :=
  ¬ ∃ x y, E x y ∧ name (y,x) = a

end Lax610153.PhaseCharts
end

-- Lax610153.CyclePhase
section
namespace Lax610153.CyclePhase

open Lax610153.PhaseNames Lax610153.PhaseCharts Lax610153.Walks Lax610153.Bands

open Lax610153.Traversals Lax610153.ReturnTests Lax610153.ReturnBands Lax610153.Trimming

variable {α : Type} {s : ℕ}

structure PeriodRow (P E : Walks.System) (name : Edge → α) (s : ℕ)
    (f : ℤ → α) (p l : ℕ) (h : ℝ ≃o ℝ) (num : ℝ → ℤ) : Prop where
  circuit : Circuit P (bases P E name s f) l h num
  nearestAt : ∀ b, Occurs (jump P E) name s f b → nearest P E s name (b p) l (b 0)
  times : ∀ b, Occurs (jump P E) name s f b →
    h (time (afterEdge (b 0))) = time (afterEdge (b p))

end Lax610153.CyclePhase
end

-- Lax610153.CycleRows
section
namespace Lax610153.CycleRows

open Lax610153.CyclePhase Lax610153.PhaseNames Lax610153.PhaseCharts

open Lax610153.Traversals Lax610153.Walks Lax610153.TimeRanges

open Lax610153.Bands Lax610153.ReturnBands Lax610153.ItineraryWindows

open scoped Classical

variable {α : Type} {s : ℕ}

def chosenRow (P E : Walks.System) (name : Edge → α) (J : α → α)
    (positive : α → Prop) (s : ℕ) (f : ℤ → α) (p l : ℕ)
    (h : ℝ ≃o ℝ) (num : ℝ → ℤ) :=
  selected (eligiblePhase (jump P E) name s positive) J f ∧
    Least s f p ∧ PeriodRow P E name s f p l h num

def rows (P E : Walks.System) (name : Edge → α) (J : α → α)
    (positive : α → Prop) (r : Fin s) :=
  {K : Set Tick | K.Nonempty ∧ ∃ f p l h num, chosenRow P E name J positive s f p l h num ∧
    ∃ i < l, K = (fun x => route P x i) '' trimmed (bases P E name s f) h num r}

def copies (F : Set (Set Tick)) := F ∪ (fun K => other '' K) '' F

def removeRows (V : Walks.System) (F : Set (Set Tick)) : Walks.System :=
  fun x y => V x y ∧ x ∉ ⋃₀ copies F ∧ y ∉ ⋃₀ copies F

def returnsOn (P : Walks.System) (I : Set Tick) (n : ℕ) : Walks.System :=
  fun x y => ∃ u ∈ I, ∃ i < n, route P u i = x ∧ other (route P u (i+1)) = y ∧
    (i+1 = n → route P u n ∈ I)

def stores (P E : Walks.System) (name : Edge → α) (J : α → α)
    (positive : α → Prop) (r : Fin s) : Walks.System :=
  fun x y => ∃ f p l h num, chosenRow P E name J positive s f p l h num ∧
    returnsOn P (trimmed (bases P E name s f) h num r) l x y

end Lax610153.CycleRows
end

-- Lax610153.CycleCosts
section
namespace Lax610153.CycleCosts

open Lax610153.Groups Lax610153.Predecessor Lax610153.Bands

open Lax610153.StripBounds Lax610153.Versions Lax610153.Strips

open Lax610153.CycleRows Lax610153.PhaseCharts Lax610153.Traversals

open Lax610153.WindowTests Lax610153.ReturnTests Lax610153.Deletions

open Lax610153.Availability Lax610153.LocalStrips

open scoped Classical

variable {B : Cell} {T : Source B} {m s : ℕ} {α : Type}

def cycleCost (s k y z : ℕ) :=
  (2*s*(k+1)+1) * (2*(y+2*z)) * (s*(k+1))

noncomputable def formalCost (out : Record T m s) (k a b y z : ℕ) :=
  a + 2 * (chartSize out b + 4 * (4*s*(k+1)+2) * (2*(y+2*z)))

noncomputable def residualCost (out : Record T m s) (k a b y z : ℕ) :=
  48 * (formalCost out k a b y z + 2*cycleCost s k y z + 2*out.D.ncard) + 24*T.U.ncard

def reserved (F E : Walks.System) (U : Systems m) (w : TimeRanges.Tick → Fin m)
    (names : Fin m → Edge → α × α) (v : Fin m) (r : Fin s) :=
  rows (prior F E U w v) (newly E w v) (names v) Prod.swap
    (goodBank (kept E w v) (names v)) r

def cycles (F E : Walks.System) (U : Systems m) (w : TimeRanges.Tick → Fin m)
    (names : Fin m → Edge → α × α) (v : Fin m) (r : Fin s) :=
  stores (prior F E U w v) (newly E w v) (names v) Prod.swap
    (goodBank (kept E w v) (names v)) r

noncomputable def residual [Fintype α] (F E : Walks.System) (U : Systems m)
    (w : TimeRanges.Tick → Fin m) (names : Fin m → Edge → α × α)
    (ch : Deletions.Choice m s (Alphabet s (α × α))) (v : Fin m) :=
  removeRows (formal F E U w (actualTests s F E U w names) ch v)
    (reserved F E U w names v (ch.shift v))

end Lax610153.CycleCosts
end

-- Lax610153.CycleOutput
section
namespace Lax610153.CycleOutput

open Lax610153.Groups Lax610153.Predecessor Lax610153.Bands

open Lax610153.StripBounds Lax610153.Versions Lax610153.Strips

open Lax610153.CycleRows Lax610153.CycleCosts Lax610153.PhaseCharts Lax610153.Traversals

open Lax610153.WindowTests Lax610153.ReturnTests Lax610153.Deletions

open Lax610153.Availability Lax610153.LocalStrips Lax610153.ReturnBands

open Lax610153.TimeRanges Lax610153.Walks Lax610153.Orientation Lax610153.ItineraryWindows

open scoped Classical

variable {B : Cell} {T : Source B} {m s : ℕ} {α : Type}

noncomputable def pathCost (out : Record T m s) (k a b y z : ℕ) :=
  (base s*(k+1)+1)^2 *
    (24*(residualCost out k a b y z + 2*cycleCost s k y z + 2*out.D.ncard) + 12*T.U.ncard)

def cyclicWalk (P E : Walks.System) (name : Edge → α × α) (positive : α × α → Prop)
    (r : Fin s) (n : ℕ) (a : ℕ → Tick) :=
  ∃ f p l h num, chosenRow P E name Prod.swap positive s f p l h num ∧
    n ≤ s*l ∧
    let D := trimmed (bases P E name s f) h num r
    follows (fun x y => returnsOn P D l x y ∨ returnsOn P D l y x) n a

variable [Fintype α]

def allowed (F E : Walks.System) (U : Systems m) (w : Tick → Fin m)
    (names : Fin m → Edge → α × α) (ch : Deletions.Choice m s (Alphabet s (α × α)))
    (v : Fin m) (n : ℕ) (a : ℕ → Tick) :=
  follows (residual F E U w names ch v) n a ∨
    cyclicWalk (prior F E U w v) (newly E w v) (names v)
      (goodBank (kept E w v) (names v)) (ch.shift v) n a

def packed (out : Record T m s) (F E : Walks.System) (U : Systems m) (w : Tick → Fin m)
    (names : Fin m → Edge → α × α) (ch : Deletions.Choice m s (Alphabet s (α × α)))
    (v : Fin m) (k a b y z : ℕ) :=
  let W := reserved F E U w names v (ch.shift v)
  let C := cycles F E U w names v (ch.shift v)
  let R := residual F E U w names ch v
  let D := actualTests s F E U w names
  W.Finite ∧ W.ncard ≤ cycleCost s k y z ∧
  (∀ K ∈ W, Band K ∧ K ⊆ states out) ∧
  (∀ I ∈ W, ∀ J ∈ W, ∀ x ∈ I, ∀ y ∈ J, x.1 = y.1 → I = J ∧ x = y) ∧
  (∀ x y, C x y → formal F E U w D ch v x y) ∧
  (∀ x y, inserted F E U w D ch v x y → C x y ∨ C y x ∨ R x y) ∧
  (∀ n a, allowed F E U w names ch v n a →
    follows (prior F E U w v) n a ∧ ((Finset.range n).filter (newAt E a)).card < base s) ∧
  Paired R ∧ ∃ V, Tiling (states out \ ⋃₀ copies W) R V ∧
    (locations V).ncard ≤ pathCost out k a b y z

end Lax610153.CycleOutput
end
