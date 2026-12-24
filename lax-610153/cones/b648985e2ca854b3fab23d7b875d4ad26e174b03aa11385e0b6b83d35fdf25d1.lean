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

structure Free (S : ι → Segment) (A : Finset ι) (B : Box ℝ) : Prop where
  inside : ∀ i ∈ A, points (S i) ⊆ openBox B
  separate : (A : Set ι).PairwiseDisjoint fun i => points (S i)
  distinctY : (A : Set ι).PairwiseDisjoint fun i => heights (S i)
  distinctX : (A : Set ι).PairwiseDisjoint fun i => heights (turn (S i))

def Away (S : ι → Segment) (A : Finset ι) (O : Region) : Prop :=
  ∀ i ∈ A, Disjoint (points (S i)) O

end Lax610153.Spines
end

-- Lax610153.Combs
section
namespace Lax610153.Combs

open Lax610153.Definitions Lax610153.Ranking Lax610153.Spines

variable {ι : Type}

structure State (ι : Type) where
  free : Finset ι
  combs : Region

structure Valid (S : ι → Segment) (B : Box ℝ) (q : State ι) : Prop where
  input : Free S q.free B
  closed : IsClosed q.combs
  away : Away S q.free q.combs

noncomputable def contacts (S : ι → Segment) (A : Finset ι) (s : Segment) : Finset ι := by
  classical
  exact A.filter fun i => ∃ p ∈ points s, p ∈ points (S i)

variable [DecidableEq ι]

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

def quadrant (P : Region) (p : Point) (right up : Bool) : Prop :=
  ∃ δ : ℝ, 0 < δ ∧ ∀ x ∈ Set.Ioo 0 δ, ∀ y ∈ Set.Ioo 0 δ,
    (offset p.1 x right, offset p.2 y up) ∈ P

/-- The extra Boolean distinguishes the two incidences of a point contact. -/
def corners (P : Region) : Set (Point × Bool) :=
  {z | let q := quadrant P z.1
       let a := q true true ↔ q false false
       let b := q false true ↔ q true false
       (z.2 = false ∧ ¬ (a ↔ b)) ∨ (a ∧ b ∧ ¬ (q true true ↔ q false true))}

noncomputable def sides (P : Region) : ℕ := (corners P).ncard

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

structure Recorded {ι : Type} (S : ι → Segment) (B : Box ℝ) (q : State ι)
    (D : Set Rod) : Prop where
  valid : Valid S B q
  diagram : Diagram B D
  exactUnion : drawing D = q.combs
  reserved : ∀ i ∈ D, ∀ t ∈ q.free, Separate i.bar (S t)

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

def CutBound {ι : Type} (S : ι → Segment) (A : Finset ι) (d : ℕ) (K : Region) : Prop :=
  ∃ G : Finset Segment, G.card ≤ 2 ∧ Covers K G ∧
    ∑ s ∈ G, (contacts S A s).card ≤ 12 * (d + 2)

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

noncomputable def part : Motion → ℝ → ℝ → Motion
| flat v l r b t, s, u => flat v l r (clip b t s) (clip b t u)
| bent o a l r f, s, u => bent o a (window l r f s) (window l r f u) f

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

noncomputable def previousSize {B : Cell} (A : Source B) :=
  A.U.ncard + (missed A.M A.E A.U).ncard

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

def dummy (P : Set Cell → Set Rod) (R : Ranges) (z : Tick) : Prop :=
  ¬ ∃ i ∈ P z.1.1, R.index (z.1.1,i) = z.2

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

variable {B : Cell} {A : Source B} {N : Layout B}

end Lax610153.Walks
end

-- Lax610153.Required
section
namespace Lax610153.Required

open Lax610153.Groups Lax610153.Copies Lax610153.TimeRanges Lax610153.Panels Lax610153.Fragments

open Lax610153.Predecessor Lax610153.Extensions Lax610153.Sweeps Lax610153.Walks

variable {B : Cell}

noncomputable def eventCopy (A : Source B) (R : Ranges) (C : Set Cell) (i : Rod) (w : Stroke) :=
  stamp R ((C,i),(A.m C).time w)

def represented (A : Source B) (R : Ranges) (P : Walks.System) (j : Rod) : Prop :=
  ∃ i ∈ A.M, i.label = j.label ∧ ∃ C ∈ A.U, ∃ K ∈ A.U,
    ∃ w ∈ carried A.M A.E C, ∃ u ∈ carried A.M A.E K,
      w.tip = ⟨j,true⟩ ∧ u.tip = ⟨j,false⟩ ∧
      P (eventCopy A R C i w) (eventCopy A R K i u)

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

end Lax610153.Availability
end

-- Lax610153.Deletions
section
namespace Lax610153.Deletions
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

/-- The initial row is the whole (bounded) time interval of the frame. -/
structure Initial (A : Source B) (r : Record A m s) : Prop where
  rods : A.D = ∅
  marks : A.M = ∅
  strokes : A.E = ∅
  panel : A.U = {{B}}
  ports : A.P = fun _ => ∅
  height : A.m = fun _ => Slices.Motion.flat true B.x.lo B.x.hi B.y.lo B.y.hi
  rows : ∃ rows : Fin m → Set (Set Cell × Set ℝ), ∀ v,
    rows v = {({B},Set.Icc (r.R.lo {B}) (r.R.hi {B}))} ∧ (rows v).ncard = 1
  limits : r.R.lo {B} = B.y.lo ∧ r.R.hi {B} = B.y.hi
  covers : ((A.m {B}).part (r.R.lo {B}) (r.R.hi {B})).region = Regions.boxSet B
  dummies : ∀ t d, dummy A.P r.R (({B},t),d)
  idle : ∀ v a b, ¬r.U v a b
  start : ∀ v a n, r.X v a n ↔ n = 0 ∧ a.1.1 = {B} ∧
    a.1.2 ∈ Set.Icc (r.R.lo {B}) (r.R.hi {B})
  common : r.D = ∅
  cost : previousSize A = 1

variable {A T : Source B} {N : Layout B} {ι α : Type}

end Lax610153.Versions
end

-- Lax610153.Levels
section
namespace Lax610153.Levels

open Lax610153.Groups Lax610153.Spines Lax610153.Combs Lax610153.Extensions

open Lax610153.Transfer Lax610153.Predecessor Lax610153.Subdivision

open Lax610153.Update Lax610153.Versions Lax610153.Required

variable {ι α : Type} {S : ι → Segment} {B : Cell} {m s : ℕ}

structure Level (S : ι → Segment) (B : Cell) (m s : ℕ) where
  q : State ι
  A : Source B
  book : Record A m s
  recorded : Recorded S B q A.D
  ready : Initial A book ∨ A.M.Nonempty

variable [DecidableEq ι] [LinearOrder α]

end Lax610153.Levels
end

-- Lax610153.SegmentTrees
section
namespace Lax610153.SegmentTrees

open Lax610153.Definitions Lax610153.Regions Lax610153.Spines Lax610153.Ranking

inductive RegionTree (W : ℕ) : Region → Set Region → Prop
  | leaf (P : Region) (reg : IsRegion P) (budget : sides P ≤ W) : RegionTree W P {P}
  | split (P : Region) (children : Finset Region) (V : Region → Set Region)
      (reg : IsRegion P) (ne : children.Nonempty)
      (cover : (⋃ Q ∈ children, Q) = P)
      (apart : (children : Set Region).PairwiseDisjoint interior)
      (budget : sides P + (∑ Q ∈ children, sides Q) ≤ W)
      (below : ∀ Q ∈ children, RegionTree W Q (V Q)) :
      RegionTree W P (⋃ Q ∈ children, V Q)

end Lax610153.SegmentTrees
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

def block (h : ℝ ≃o ℝ) (n : ℝ → ℤ) (s : ℕ) (r : Fin s) (x : ℝ) : Set ℝ :=
  if h x = x then {x} else
    {y ∈ component h x | (n y - r.val) / (s : ℤ) = (n x - r.val) / (s : ℤ)}

end Lax610153.Returns
end

-- Lax610153.Paths
section
namespace Lax610153.Paths
end Lax610153.Paths
end

-- Lax610153.Bands
section
namespace Lax610153.Bands

open Lax610153.TimeRanges Lax610153.Orientation Lax610153.Walks Lax610153.Groups

open Lax610153.Paths Lax610153.Predecessor Lax610153.Versions

def time (x : Tick) := x.1.2

end Lax610153.Bands
end

-- Lax610153.Strips
section
namespace Lax610153.Strips

open Lax610153.TimeRanges Lax610153.Orientation Lax610153.Walks Lax610153.Groups

open Lax610153.Paths Lax610153.Bands Lax610153.Schedules

structure Strip where
  start : Set Tick
  len : ℕ
  route : Tick → ℕ → Tick

def row (u : Strip) (i : ℕ) := (fun x => u.route x i) '' u.start

def locations (U : Set Strip) := {p : Strip × ℕ | p.1 ∈ U ∧ p.2 ≤ p.1.len}

end Lax610153.Strips
end

-- Lax610153.Traversals
section
namespace Lax610153.Traversals
end Lax610153.Traversals
end

-- Lax610153.ItineraryWindows
section
namespace Lax610153.ItineraryWindows
end Lax610153.ItineraryWindows
end

-- Lax610153.BandMaps
section
namespace Lax610153.BandMaps
end Lax610153.BandMaps
end

-- Lax610153.ReturnBands
section
namespace Lax610153.ReturnBands
end Lax610153.ReturnBands
end

-- Lax610153.PhaseCharts
section
namespace Lax610153.PhaseCharts
end Lax610153.PhaseCharts
end

-- Lax610153.CycleRows
section
namespace Lax610153.CycleRows
end Lax610153.CycleRows
end

-- Lax610153.CyclicStrip
section
namespace Lax610153.CyclicStrip

open Lax610153.Groups Lax610153.TimeRanges Lax610153.Walks Lax610153.Orientation

open Lax610153.Bands Lax610153.ItineraryWindows Lax610153.Returns

open scoped Classical

structure Cycle (s : ℕ) where
  base : Set Tick
  len : ℕ
  row : ℕ → Tick → Tick
  h : ℝ ≃o ℝ
  num : ℝ → ℤ
  shift : Fin s

variable {s : ℕ}

def advance (C : Cycle s) (x : Tick) (i : ℕ) (y : Tick) (j : ℕ) :=
  (i+1 < C.len ∧ y = x ∧ j = i+1) ∨
    (i+1 = C.len ∧ time y = C.h (time x) ∧ j = 0)

def arc (C : Cycle s) (D : Set Tick) (a b : Tick) :=
  ∃ x ∈ D, ∃ i < C.len, ∃ y ∈ D, ∃ j < C.len,
    advance C x i y j ∧ C.row i x = a ∧ other (C.row j y) = b

def edges (C : Cycle s) (D : Set Tick) : Walks.System :=
  fun a b => arc C D a b ∨ arc C D b a

def part (C : Cycle s) (W : Set ℝ) := C.base ∩ time ⁻¹' W

def guard (C : Cycle s) : Walks.System :=
  fun a b => ∃ z ∈ time '' C.base, edges C (part C (block C.h C.num s C.shift z)) a b

def occupies (C : Cycle s) (D : Set Tick) (a : Tick) :=
  ∃ x ∈ D, ∃ i < C.len, (C.row i x).1 = a.1

end Lax610153.CyclicStrip
end

-- Lax610153.StripFamily
section
namespace Lax610153.StripFamily

open Lax610153.TimeRanges Lax610153.Walks Lax610153.Orientation Lax610153.Groups

open Lax610153.Predecessor Lax610153.Bands Lax610153.BandMaps Lax610153.ItineraryWindows

open Lax610153.Versions (Record base)

open Lax610153.CyclicStrip Lax610153.Availability Lax610153.ReturnBands Lax610153.Returns

open Lax610153.CycleRows Lax610153.PhaseCharts Lax610153.Traversals

open scoped Classical

variable {B : Cell} {A : Source B} {m s : ℕ}

structure Layer (s : ℕ) where
  path : Walks.System
  rings : Set (Cycle s)

def protectedPairs (M : Layer s) : Walks.System :=
  fun x y => M.path x y ∨ ∃ C ∈ M.rings, guard C x y

end Lax610153.StripFamily
end

-- Lax610153.PrefixOrder
section
namespace Lax610153.PrefixOrder

open Lax610153.CyclicStrip Lax610153.Returns Lax610153.Bands Lax610153.TimeRanges

variable {s : ℕ}

noncomputable def offset (C : Cycle s) (x : ℝ) :=
  ((C.num x - (C.shift.val : ℤ)) % (s : ℤ)).toNat

noncomputable def anchor (C : Cycle s) (x : ℝ) :=
  (C.h.symm : ℝ → ℝ)^[offset C x] x

def cluster (C : Cycle s) (z : ℝ) := block C.h C.num s C.shift z

def upto (C : Cycle s) (z : ℝ) :=
  {x | x < z ∧ x ∉ cluster C z} ∪ {x ∈ cluster C z | anchor C x ≤ anchor C z}

def reading (C : Cycle s) (z : ℝ) (a : Tick) :=
  occupies C (part C (upto C z)) a

end Lax610153.PrefixOrder
end

-- Lax610153.MixedCost
section
namespace Lax610153.MixedCost
end Lax610153.MixedCost
end

-- Lax610153.MixedUpdate
section
namespace Lax610153.MixedUpdate
end Lax610153.MixedUpdate
end

-- Lax610153.RowAccounting
section
namespace Lax610153.RowAccounting

open Lax610153.TimeRanges Lax610153.Walks Lax610153.Orientation Lax610153.Groups

open Lax610153.Predecessor Lax610153.Bands Lax610153.BandMaps Lax610153.ItineraryWindows

open Lax610153.Versions (Record base)

open Lax610153.CyclicStrip Lax610153.Availability Lax610153.ReturnBands Lax610153.Returns

open Lax610153.CycleRows Lax610153.PhaseCharts Lax610153.Traversals

open scoped Classical

variable {B : Cell} {A : Source B} {m s : ℕ}

open Lax610153.StripFamily Lax610153.Strips

def slots (M : Layer s) := {p : Cycle s × ℕ | p.1 ∈ M.rings ∧ p.2 < p.1.len}

noncomputable def totalRows (M : Fin m → Layer s) (V : Fin m → Set Strip) :=
  ∑ v, ((locations (V v)).ncard + (slots (M v)).ncard)

noncomputable def size (r : Record A m s) (M : Fin m → Layer s) (V : Fin m → Set Strip) :=
  previousSize A + r.D.ncard + totalRows M V

end Lax610153.RowAccounting
end

-- Lax610153.StripSchedule
section
namespace Lax610153.StripSchedule

open Lax610153.TimeRanges Lax610153.Walks Lax610153.Orientation Lax610153.Groups

open Lax610153.Predecessor Lax610153.Bands Lax610153.BandMaps Lax610153.ItineraryWindows

open Lax610153.Versions (Record base)

open Lax610153.CyclicStrip Lax610153.Availability Lax610153.ReturnBands Lax610153.Returns

open Lax610153.CycleRows Lax610153.PhaseCharts Lax610153.Traversals

open scoped Classical

variable {B : Cell} {A : Source B} {m s : ℕ}

open Lax610153.StripFamily Lax610153.Strips Lax610153.RowAccounting Lax610153.MixedCost

open Lax610153.MixedUpdate Lax610153.Spines Lax610153.Combs Lax610153.Transfer

open Lax610153.Subdivision Lax610153.Refinement Lax610153.Update Lax610153.Levels

open Lax610153.Versions

variable {ι α : Type} {S : ι → Segment} {T : Source B}

structure Sheet (m s : ℕ) where
  layers : Fin m → Layer s
  paths : Fin m → Set Strip

noncomputable def Q (r : Record A m s) (X : Sheet m s) :=
  RowAccounting.size r X.layers X.paths

variable [DecidableEq ι] [LinearOrder α]

end Lax610153.StripSchedule
end

-- Lax610153.StripPrefixes
section
namespace Lax610153.StripPrefixes

open Lax610153.TimeRanges Lax610153.Walks Lax610153.Orientation Lax610153.Groups

open Lax610153.Predecessor Lax610153.Bands Lax610153.BandMaps Lax610153.ItineraryWindows

open Lax610153.Versions (Record base)

open Lax610153.CyclicStrip Lax610153.Availability Lax610153.ReturnBands Lax610153.Returns

open Lax610153.CycleRows Lax610153.PhaseCharts Lax610153.Traversals

open scoped Classical

variable {B : Cell} {A : Source B} {m s : ℕ}

open Lax610153.StripFamily Lax610153.Strips Lax610153.PrefixOrder Lax610153.StripSchedule

def pathReading (u : Strip) (z : ℝ) (a : Tick) :=
  ∃ x ∈ u.start, time x ≤ z ∧ ∃ i ≤ u.len, (u.route x i).1 = a.1

end Lax610153.StripPrefixes
end

-- Lax610153.BandRegions
section
namespace Lax610153.BandRegions

open Lax610153.Groups Lax610153.Predecessor Lax610153.TimeRanges Lax610153.Bands

open Lax610153.Definitions Lax610153.Regions

open scoped Classical

variable {B : Cell}

noncomputable def panel (I : Set Tick) : Set Cell :=
  if h : I.Nonempty then h.choose.1.1 else ∅

noncomputable def lower (I : Set Tick) := sInf (time '' I)

noncomputable def upper (I : Set Tick) := sSup (time '' I)

def sweep (A : Source B) (f : Tick → Prop) : Region :=
  {p | ∃ C ∈ A.U, ∃ a b : ℝ, a ≤ b ∧
    (∀ t ∈ Set.Ioo a b, ∃ d, f ((C,t),d)) ∧ p ∈ ((A.m C).part a b).region}

end Lax610153.BandRegions
end

-- Lax610153.WholeStrips
section
namespace Lax610153.WholeStrips

open Lax610153.Groups Lax610153.TimeRanges Lax610153.Predecessor

open Lax610153.Strips Lax610153.CyclicStrip Lax610153.StripSchedule

open Lax610153.StripPrefixes Lax610153.PrefixOrder Lax610153.BandRegions

open Lax610153.Definitions

abbrev Index (s : ℕ) := Strip ⊕ Cycle s

variable {B : Cell} {m s : ℕ}

def members (X : Sheet m s) (v : Fin m) : Set (Index s) :=
  Sum.inl '' X.paths v ∪ Sum.inr '' (X.layers v).rings

def rows : Index s → ℕ
  | .inl u => u.len + 1
  | .inr c => c.len

def atRow : Index s → ℕ → Set Tick
  | .inl u, j => row u j
  | .inr c, j => c.row j '' c.base

def whole (i : Index s) (a : Tick) :=
  ∃ j < rows i, ∃ y ∈ atRow i j, y.1 = a.1

def readAt : Index s → ℝ → Tick → Prop
  | .inl u => pathReading u
  | .inr c => reading c

def zone (A : Source B) (i : Index s) : Region := sweep A (whole i)

def portion (A : Source B) (i : Index s) (t : ℝ) : Region := sweep A (readAt i t)

end Lax610153.WholeStrips
end

-- Lax610153.SweepCharges
section
namespace Lax610153.SweepCharges

open Lax610153.Definitions Lax610153.Groups Lax610153.Extensions Lax610153.Predecessor

open Lax610153.Spines Lax610153.Combs Lax610153.Panels Lax610153.Provisional

open Lax610153.TimeRanges Lax610153.BandRegions Lax610153.WholeStrips

open Lax610153.StripSchedule Lax610153.StripFamily Lax610153.Required

open Lax610153.Versions (Record)

variable {B : Cell} {ι : Type} {m s : ℕ} {A : Source B}

def respects (e : Segment) (P : Region) :=
  points e ⊆ interior P ∨ Disjoint (points e) P

def limits (S : ι → Segment) (V : Finset ι) (A : Source B) (d : ℕ) :=
  (∀ C ∈ A.U, ∀ t : Segment, points t ⊆ frontier (area C) →
    (contacts S V t).card ≤ 18*(d+2)) ∧
  (∀ C ∈ A.U, ∀ t, CutBound S V d ((A.m C).cutAt t))

def span (A : Source B) (I : Set Tick) :=
  ((A.m (panel I)).part (lower I) (upper I)).region

def protectedAt (r : Record A m s) (X : Sheet m s) (v : Fin m) (j : Rod) :=
  represented A r.R (protectedPairs (X.layers v)) j

def cutCount (W : Finset (Index s)) (cuts : Index s → Finset ℝ) :=
  ∑ i ∈ W, (cuts i).card

def followsCuts (A : Source B) (cuts : Index s → Finset ℝ) (i : Index s) (e : Segment) :=
  points e ⊆ interior (zone A i) ∧ ∀ t ∈ cuts i, respects e (portion A i t)

end Lax610153.SweepCharges
end

-- Lax610153.Slabs
section
namespace Lax610153.Slabs

open Lax610153.Definitions Lax610153.Regions Lax610153.Groups Lax610153.Predecessor

open Lax610153.Spines Lax610153.Extensions Lax610153.WholeStrips

open Lax610153.StripSchedule Lax610153.SweepCharges

open Lax610153.Versions (Record base)

open scoped Classical

variable {B : Cell} {ι : Type} {m s : ℕ} {A : Source B}

def eventAt (A : Source B) (X : Sheet m s) (v : Fin m) (p : Point) :=
  ∃ i ∈ members X v, p ∈ interior (zone A i) ∧ ∃ t, p ∈ frontier (portion A i t)

def samples (A : Source B) (X : Sheet m s) (v : Fin m) (M : Finset Point) :=
  (∀ p ∈ M, ∃ i ∈ members X v, p ∈ interior (zone A i)) ∧
    ∀ i ∈ members X v, ∀ x ∈ interior (zone A i),
      ∃! p, p ∈ M ∧ p ∈ connectedComponentIn (interior (zone A i)) x

structure Division (A : Source B) (X : Sheet m s) (v : Fin m) (G : ℕ)
    (M : Finset Point) (cuts : Index s → Finset ℝ) (V : Index s → Finset Region) : Prop where
  number : ∀ i ∈ members X v, (V i).card ≤ (cuts i).card + 1
  cover : ∀ i ∈ members X v, (⋃ T ∈ V i, T) = zone A i
  apart : ∀ i ∈ members X v, (V i : Set Region).PairwiseDisjoint interior
  geometry : ∀ i ∈ members X v, ∀ T ∈ V i,
    IsRegion T ∧ sides T ≤ 128 * ((s+1)*(base s)^m)^2
  limit : ∀ i ∈ members X v, ∀ T ∈ V i, (M.filter (· ∈ interior T)).card < G
  support : ∀ i ∈ members X v, ∀ t ∈ cuts i,
    ∃ p ∈ M, p ∈ interior (zone A i) ∧ p ∈ frontier (portion A i t)
  located : ∀ i ∈ members X v, ∀ e, followsCuts A cuts i e →
    ∃! T, T ∈ V i ∧ points e ⊆ interior T

def inOneSlab (X : Sheet m s) (v : Fin m) (V : Index s → Finset Region) (e : Segment) :=
  ∃! p : Index s × Region,
    p.1 ∈ members X v ∧ p.2 ∈ V p.1 ∧ points e ⊆ interior p.2

structure Losses (S : ι → Segment) (free : Finset ι) (d : ℕ)
    (r : Record A m s) (X : Sheet m s) (v : Fin m)
    (V : Index s → Finset Region) (cost : ℕ) (J : Finset Rod) (F : Finset ι) : Prop where
  assigned : J.card ≤ 2 * cost
  subset : F ⊆ free
  crossing : F.card ≤ 168*(d+2)*cost
  paired : ∀ j ∉ J, protectedAt r X v j → inOneSlab X v V j.bar
  unassigned : ∀ b ∈ free, b ∉ F → inOneSlab X v V (S b) ∧
    ∃ i ∈ members X v, ∃ j < rows i, points (S b) ⊆ interior (span A (atRow i j))

end Lax610153.Slabs
end

-- Lax610153.Overlay
section
namespace Lax610153.Overlay

open Lax610153.Definitions Lax610153.Regions Lax610153.Groups Lax610153.Predecessor

open Lax610153.Spines Lax610153.Extensions Lax610153.WholeStrips

open Lax610153.StripSchedule Lax610153.SweepCharges Lax610153.Slabs

open Lax610153.SegmentTrees Lax610153.Levels Lax610153.Schedules

open Lax610153.Versions (Record base)

open scoped Classical

variable {B : Cell} {ι : Type} {m s : ℕ} {S : ι → Segment}

structure Memory where
  earlier : Finset Region
  marks : Finset Point

def interiorCorners (B : Cell) (H : Finset Region) : Set Point :=
  interior (boxSet B) ∩ ⋃ P ∈ H, Prod.fst '' corners P

structure Stage (ι : Type) (s : ℕ) where
  x : ℝ ≃o ℝ
  y : ℝ ≃o ℝ
  strips : Finset (Index s)
  cuts : Index s → Finset ℝ
  slabs : Index s → Finset Region
  next : Memory
  exceptions : Finset Rod
  free : Finset ι

def shift (D : Stage ι s) (p : Point) : Point := (D.x p.1,D.y p.2)

noncomputable def selected (D : Stage ι s) := cutCount D.strips D.cuts

noncomputable def scaleCost (k : Level S B m s) (X : Sheet m s) (D : Stage ι s) :=
  Q k.book X + (s+1)*(base s)^m * selected D

structure AtScale (F : Finset Segment) (v : Fin m) (G d : ℕ) (H : Memory)
    (k l : Level S B m s) (X Y : Sheet m s) (D : Stage ι s) : Prop where
  index : (D.strips : Set (Index s)) = members X v
  axes : piecewise D.x ∧ piecewise D.y ∧ shift D '' boxSet B = boxSet B
  keep : ∀ e ∈ F, ∀ P ∈ H.earlier,
    points e ⊆ interior P → points e ⊆ interior (shift D '' P)
  stay : ∀ i ∈ members X v, ∀ p ∈ H.marks, p ∈ interior (zone k.A i) →
    shift D p ∈ connectedComponentIn (interior (zone k.A i)) p
  sample : samples l.A Y v D.next.marks
  memory : D.next.earlier = H.earlier.image (fun P => shift D '' P) ∪ D.strips.biUnion D.slabs
  chosen : ∃ M : Finset Point,
    (M : Set Point) = (shift D '' interiorCorners B H.earlier) ∪ D.next.marks ∧
    (∀ p ∈ M, eventAt k.A X v p) ∧ Division k.A X v G M D.cuts D.slabs
  trees : ∀ i ∈ members X v,
    RegionTree (192*((s+1)*(base s)^m)^2) (zone k.A i) (D.slabs i : Set Region)
  losses : Losses S k.q.free d k.book X v D.slabs (scaleCost k X D) D.exceptions D.free
  markCount : G * selected D ≤ (interiorCorners B H.earlier).ncard + 2 * Q l.book Y
  cornerCount : (interiorCorners B D.next.earlier).ncard ≤ (interiorCorners B H.earlier).ncard +
    128*((s+1)*(base s)^m)^2 * (Q k.book X + selected D)

inductive Partitions (F : Finset Segment) (v : Fin m) (G : ℕ) :
    Memory → List (Level S B m s × Sheet m s) → List ℕ → List (Stage ι s) → Prop
  | last {H} {k : Level S B m s} {X d} (terminal : limits S k.q.free k.A d) :
      Partitions F v G H [(k,X)] [d] []
  | more {H} {k l : Level S B m s} {X Y d ds D tail rest}
      (here : AtScale F v G d H k l X Y D)
      (later : Partitions F v G D.next ((l,Y)::tail) ds rest) :
      Partitions F v G H ((k,X)::(l,Y)::tail) (d::ds) (D::rest)

end Lax610153.Overlay
end
