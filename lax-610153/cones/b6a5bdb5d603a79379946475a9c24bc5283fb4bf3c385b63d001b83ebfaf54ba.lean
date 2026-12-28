-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.List.Basic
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

def Meets (s : Segment) (a b c : ℝ) : Prop :=
  ∃ x ∈ Set.Icc a b, (x, c) ∈ points s

def Crosses (s : Segment) (a b c : ℝ) : Prop :=
  s.vertical = true ∧ s.level ∈ Set.Ioo a b ∧ c ∈ Set.Ioo s.lo s.hi

variable {ι : Type}

noncomputable def hits (S : ι → Segment) (A : Finset ι) (a b c : ℝ) : Finset ι := by
  classical
  exact A.filter fun i => Meets (S i) a b c

noncomputable def crossings (S : ι → Segment) (A : Finset ι) (a b c : ℝ) : Finset ι := by
  classical
  exact A.filter fun i => Crosses (S i) a b c

def levels (S : ι → Segment) (A : Finset ι) : Set ℝ := ⋃ i ∈ A, heights (S i)

structure Free (S : ι → Segment) (A : Finset ι) (B : Box ℝ) : Prop where
  inside : ∀ i ∈ A, points (S i) ⊆ openBox B
  separate : (A : Set ι).PairwiseDisjoint fun i => points (S i)
  distinctY : (A : Set ι).PairwiseDisjoint fun i => heights (S i)
  distinctX : (A : Set ι).PairwiseDisjoint fun i => heights (turn (S i))

def Away (S : ι → Segment) (A : Finset ι) (O : Region) : Prop :=
  ∀ i ∈ A, Disjoint (points (S i)) O

/-- The clearance tolerance bounds how far the endpoints extend past
the outermost crossings. There is no prescribed minimum clearance. -/
structure Choice where
  xs : Finset ℝ
  ys : Finset ℝ
  tol : ℝ
  pos : 0 < tol

structure Admissible (S : ι → Segment) (A : Finset ι) (B : Box ℝ) (O : Region)
    (G : Choice) (l r y : ℝ) : Prop where
  length_pos : l < r
  inside : trace l r y ⊆ openBox B
  avoids : Disjoint (trace l r y) O
  support : y ∉ (G.ys : Set ℝ) ∪ levels S A
  left : l ∉ (G.xs : Set ℝ) ∪ levels (turn ∘ S) A
  right : r ∉ (G.xs : Set ℝ) ∪ levels (turn ∘ S) A
  transverse : hits S A l r y = crossings S A l r y
  nearLeft : ∃ i ∈ crossings S A l r y, (S i).level < l + G.tol
  nearRight : ∃ i ∈ crossings S A l r y, r < (S i).level + G.tol

def addComb (S : ι → Segment) (H : Finset ι) (O : Region) (l r y : ℝ) : Region :=
  O ∪ trace l r y ∪ ⋃ i ∈ H, points (S i)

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

def flipBox (B : Box ℝ) : Box ℝ := ⟨B.y, B.x⟩

def flipState (q : State ι) : State ι := ⟨q.free, Prod.swap ⁻¹' q.combs⟩

structure Valid (S : ι → Segment) (B : Box ℝ) (q : State ι) : Prop where
  input : Free S q.free B
  closed : IsClosed q.combs
  away : Away S q.free q.combs

noncomputable def contacts (S : ι → Segment) (A : Finset ι) (s : Segment) : Finset ι := by
  classical
  exact A.filter fun i => ∃ p ∈ points s, p ∈ points (S i)

variable [DecidableEq ι]

noncomputable def insertComb (S : ι → Segment) (q : State ι) (l r y : ℝ) : State ι :=
  let H := crossings S q.free l r y
  ⟨q.free \ H, addComb S H q.combs l r y⟩

def Draw (S : ι → Segment) (B : Box ℝ) (G : Choice) (d : ℕ) (q q' : State ι) : Prop :=
  ∃ l r y, Admissible S q.free B q.combs G l r y ∧
    d ≤ (crossings S q.free l r y).card ∧ q' = insertComb S q l r y

abbrev Rules (ι : Type) := State ι → Bool → Choice

def Step (S : ι → Segment) (B : Box ℝ) (g : Rules ι) (d : ℕ) (q q' : State ι) : Prop :=
  Draw S B (g q false) d q q' ∨
    Draw (turn ∘ S) (flipBox B) (g q true) d (flipState q) (flipState q')

def Stopped (S : ι → Segment) (B : Box ℝ) (g : Rules ι) (d : ℕ) (q : State ι) : Prop :=
  ∀ q', ¬Step S B g d q q'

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

/-- The closed hull of a finite subset of a line. Include singletons. -/
def Hull (S H : Set ℝ) : Prop :=
  S ⊆ H ∧ (H = ∅ ∨ ∃ l ∈ S, ∃ r ∈ S, l ≤ r ∧ H = Set.Icc l r)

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

def graphOf (Z : Set (Entry × Entry)) (H : Entry × Entry → Set ℝ)
    (old new : Entry → ℝ → ℝ) (x y : Copy) : Prop :=
  (x.1,y.1) ∈ Z ∧ ∃ t ∈ H (x.1,y.1), old x.1 t = x.2 ∧ new y.1 t = y.2

def PartialMatching {α : Type} (R : α → α → Prop) : Prop :=
  (∀ x y z, R x y → R x z → y = z) ∧ (∀ x y z, R y x → R z x → y = z)

def position (x : Copy) : Set Cell × ℝ := (x.1.1,x.2)

def Coherent (R : Copy → Copy → Prop) : Prop :=
  ∀ x y z w, R x y → R z w → position y = position w → position x = position z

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

open Lax610153.Transfer Lax610153.Schedules Lax610153.Copies

open Lax610153.Sweeps Lax610153.Extensions Lax610153.Groups

open Lax610153.Panels Lax610153.Arms

def Live (Z : Set (Entry × Entry)) (H : Entry × Entry → Set ℝ) : Set (Entry × Entry) :=
  {z ∈ Z | (H z).Nonempty}

def Correspondence (f g : ℝ → ℝ) (H : Set ℝ) : Prop :=
  ∃ k : ℝ → ℝ, Clock k ∧ piecewise k ∧ (∀ t, k (f t) = g t) ∧
    Set.BijOn k (f '' H) (g '' H) ∧
    (H = ∅ ∨ ∃ a b c d : ℝ, a ≤ b ∧ c ≤ d ∧ f '' H = Set.Icc a b ∧ g '' H = Set.Icc c d)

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

abbrev Slot := ℝ × ℝ

def holds (N : Layout B) (K : Set Cell) (s : Slot) : Set Stroke :=
  {w ∈ carried N.M N.E K | (N.m K).time w ∈ Set.Ioo s.1 s.2}

noncomputable def slice (N : Layout B) (K : Set Cell) (s : Slot) :=
  (N.m K).part s.1 s.2

def past (A : Source B) (C : Set Cell) (w : Stroke) : Prop :=
  ∃ u ∈ carried A.M A.E C, u.tip = w.tip

end Lax610153.Subdivision
end

-- Lax610153.Children
section
namespace Lax610153.Children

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

open Lax610153.Subdivision

structure Child where
  m : Motion
  arms : Set Stroke

variable {B : Cell}

def active (N : Layout B) (K : Set Cell) (p : Child) (i : Rod) : Prop :=
  i ∈ N.P K ∧ ∃ w ∈ p.arms, i.label = w.tip.rod.label

def feeds (A : Source B) (N : Layout B) (K : Set Cell) (p : Child) (i : Rod) (C : Set Cell) : Prop :=
  i ∈ N.P K ∧ C ∈ A.U ∧ ∃ w ∈ p.arms, i.label = w.tip.rod.label ∧ past A C w

structure Ready (A : Source B) (N : Layout B) (K : Set Cell) (s : Slot) (p : Child) : Prop where
  valid : p.m.valid
  sub : p.m.region ⊆ (slice N K s).region
  assigned : p.arms ⊆ holds N K s
  fits : ∀ w ∈ p.arms, ∀ x, AtBase N.M w.tip.rod x → p.m.fits w x
  distinct : Set.InjOn p.m.time p.arms
  shared : ∀ i C j Q, feeds A N K p i C → feeds A N K p j Q →
    C = Q ∧ (i ≠ j → p.m.readPort = (A.m C).readPort)

/-- A finite refinement indexed by the actual groups of boxes. -/
structure Family (A : Source B) (N : Layout B) where
  U : Set (Set Cell)
  host : Set Cell → Set Cell
  slot : Set Cell → Slot
  part : Set Cell → Child
  finite : U.Finite
  count : U.ncard ≤ 34 * (2 * (A.U.ncard + (missed A.M A.E A.U).ncard) + 3 * N.U.ncard)
  parent : ∀ C ∈ U, host C ∈ N.U
  interval : ∀ C ∈ U, (slot C).1 < (slot C).2
  ready : ∀ C ∈ U, Ready A N (host C) (slot C) (part C)
  boxes : ∀ C ∈ U, C.Finite ∧ C.ncard ≤ 2 ∧ (∀ R ∈ C, proper R) ∧
    (interior (area C)).Nonempty ∧ area C = (part C).m.region
  cover : ∀ z ∈ boxSet B, ∃ C ∈ U, z ∈ area C
  apart : U.PairwiseDisjoint (fun C => interior (area C))
  retain : ∀ K ∈ N.U, ∀ w ∈ carried N.M N.E K, ∃ C ∈ U, host C = K ∧ w ∈ (part C).arms
  runs : ∀ C ∈ U, ∀ Q ∈ U, C ≠ Q → host C = host Q →
    ∀ i, active N (host C) (part C) i → active N (host Q) (part Q) i →
      (slot C).2 ≤ (slot Q).1 ∨ (slot Q).2 ≤ (slot C).1

namespace Family

def ports {A : Source B} {N : Layout B} (G : Family A N) (C : Set Cell) :=
  {i | active N (G.host C) (G.part C) i}

noncomputable def clockAt {A : Source B} {N : Layout B} (G : Family A N) (z : Entry) :=
  (G.part z.1).m.readPort z.2

def bases {A : Source B} {N : Layout B} (G : Family A N) (z : Entry) :=
  (fun w : Stroke => w.tip.rod.bar.level) '' {w ∈ (G.part z.1).arms | z.2.label = w.tip.rod.label}

end Family

end Lax610153.Children
end

-- Lax610153.Refinement
section
namespace Lax610153.Refinement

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

open Lax610153.Subdivision

open Lax610153.Children

variable {B : Cell} {A : Source B} {N : Layout B}

def links (G : Children.Family A N) : Set (Entry × Entry) :=
  {z | z.2.1 ∈ G.U ∧ z.1.2 = z.2.2 ∧
    feeds A N (G.host z.2.1) (G.part z.2.1) z.2.2 z.1.1}

def returning (G : Children.Family A N) (z : Entry × Entry) : Set ℝ :=
  (fun w : Stroke => w.tip.rod.bar.level) ''
    {w ∈ (G.part z.2.1).arms | z.2.2.label = w.tip.rod.label ∧ past A z.1.1 w}

def meetings (G : Children.Family A N) (H : Entry → Set ℝ) : Set (Entry × Entry) :=
  {z | z.1 ∈ entries G.U G.ports ∧ z.2 ∈ entries G.U G.ports ∧ z.1.2 = z.2.2 ∧
    z.1.2 ∉ A.M ∧ (physical z.1).2 = true ∧ (physical z.2).2 = false ∧
    (H z.1 ∩ H z.2).Nonempty}

def paired (G : Children.Family A N) (z : Entry × Entry) : Set ℝ :=
  {t | ∃ w ∈ (G.part z.1.1).arms, ∃ u ∈ (G.part z.2.1).arms,
    w.tip.rod = u.tip.rod ∧ w.tip.high = true ∧ u.tip.high = false ∧
    z.1.2.label = w.tip.rod.label ∧ w.tip.rod.bar.level = t}

structure BaseIntervals (G : Children.Family A N) (H : Entry → Set ℝ) : Prop where
  bounds : ∀ z ∈ entries G.U G.ports, Hull (G.bases z) (H z) ∧ (H z).Nonempty ∧
    H z ⊆ interior (port (G.host z.1) z.2)
  disjoint : ∀ z ∈ entries G.U G.ports, ∀ y ∈ entries G.U G.ports,
    physical z = physical y → z ≠ y → Disjoint (H z) (H y)

structure Transfers (G : Children.Family A N) (H : Entry → Set ℝ)
    (J : Entry × Entry → Set ℝ) : Prop where
  finite : (links G).Finite
  count : (links G).ncard ≤ 2 * G.U.ncard
  intervals : ∀ z ∈ links G, Hull (returning G z) (J z) ∧ (J z).Nonempty ∧
    J z ⊆ interior (port z.1.1 z.1.2) ∧ J z ⊆ H z.2 ∧
    Correspondence (priorReading A z.1) (G.clockAt z.2) (J z)
  matching : PartialMatching (graphOf (links G) J (priorReading A) G.clockAt)
  coherent : Coherent (graphOf (links G) J (priorReading A) G.clockAt)
  actual : ∀ C ∈ A.U, ∀ K ∈ G.U, ∀ u ∈ carried A.M A.E C, ∀ w ∈ (G.part K).arms,
    u.tip = w.tip → ∃ i ∈ A.P C, i ∈ G.ports K ∧ i.label = w.tip.rod.label ∧
      graphOf (links G) J (priorReading A) G.clockAt
        ((C,i),(A.m C).time u) ((K,i),(G.part K).m.time w)

structure Pairings (G : Children.Family A N) (H : Entry → Set ℝ)
    (J : Entry × Entry → Set ℝ) : Prop where
  finite : (meetings G H).Finite
  count : (meetings G H).ncard ≤ 4 * G.U.ncard
  intervals : ∀ z ∈ meetings G H, Hull (paired G z) (J z) ∧ J z ⊆ H z.1 ∩ H z.2 ∧
    Correspondence (G.clockAt z.1) (G.clockAt z.2) (J z)
  matching : PartialMatching (graphOf (meetings G H) J G.clockAt G.clockAt)
  actual : ∀ C ∈ G.U, ∀ K ∈ G.U, ∀ w ∈ (G.part C).arms, ∀ u ∈ (G.part K).arms,
    w.tip.rod = u.tip.rod → w.tip.high = true → u.tip.high = false →
    ∀ i ∈ N.M, i ∉ A.M → i.label = w.tip.rod.label →
    i ∈ G.ports C ∧ i ∈ G.ports K ∧ graphOf (meetings G H) J G.clockAt G.clockAt
      ((C,i),(G.part C).m.time w) ((K,i),(G.part K).m.time u)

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

def live (U : Set (Set Cell)) (P : Set Cell → Set Rod) (R : Ranges) (x : Copy) : Prop :=
  x.1 ∈ entries U P ∧ inside R x

def dummy (P : Set Cell → Set Rod) (R : Ranges) (z : Tick) : Prop :=
  ¬ ∃ i ∈ P z.1.1, R.index (z.1.1,i) = z.2

def encode (R T : Ranges) (f : Copy → Copy → Prop) (a b : Tick) : Prop :=
  ∃ x y, f x y ∧ stamp R x = a ∧ stamp T y = b

def preservesPositions (F : Tick → Tick → Prop) : Prop :=
  ∀ x y z w, F x y → F z w → y.1 = w.1 → x.1 = z.1

structure Within (U : Set (Set Cell)) (P : Set Cell → Set Rod)
    (W : Set Cell → Set Stroke) (m : Set Cell → Motion)
    (span : Entry → Set ℝ) (R : Ranges) : Prop where
  range : ∀ C ∈ U, R.lo C < R.hi C
  events : ∀ C ∈ U, ∀ w ∈ W C, (m C).time w ∈ Set.Ioo (R.lo C) (R.hi C)
  readings : ∀ z ∈ entries U P, ∀ t ∈ span z, inside R (z,(m z.1).readPort z.2 t)
  tails : ∀ C ∈ U, ∀ t ∉ Set.Ioo (R.lo C) (R.hi C), (m C).cutAt t = ∅
  injective : ∀ C ∈ U, Set.InjOn (fun i => R.index (C,i)) (P C)

variable {B : Cell} {A : Source B} {N : Layout B}

structure Bounded (G : Children.Family A N) (H : Entry → Set ℝ)
    (J L : Entry × Entry → Set ℝ) (R T : Ranges) : Prop where
  old : Within A.U A.P (carried A.M A.E) A.m (fun z => port z.1 z.2) R
  current : Within G.U G.ports (fun C => (G.part C).arms)
    (fun C => (G.part C).m) (fun z => port (G.host z.1) z.2) T
  linksIn : ∀ x y, graphOf (links G) J (priorReading A) G.clockAt x y →
    live A.U A.P R x ∧ live G.U G.ports T y
  pairsIn : ∀ x y, graphOf (meetings G H) L G.clockAt G.clockAt x y →
    live G.U G.ports T x ∧ live G.U G.ports T y
  transfer : PartialMatching (encode R T (graphOf (links G) J (priorReading A) G.clockAt))
  positions : preservesPositions (encode R T (graphOf (links G) J (priorReading A) G.clockAt))
  pairing : PartialMatching (encode T T (graphOf (meetings G H) L G.clockAt G.clockAt))

end Lax610153.TimeRanges
end

-- Lax610153.Update
section
namespace Lax610153.Update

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

open Lax610153.TimeRanges

variable {B : Cell} {A : Source B} {N : Layout B}

/-- The next step receives these very panels. -/
structure Next (G : Children.Family A N) (T : Source B) : Prop where
  drawing : T.D = N.D
  marks : T.M = N.M
  strokes : T.E = N.E
  groups : T.U = G.U
  ports : T.P = G.ports
  motions : T.m = fun C => (G.part C).m
  arms : ∀ C ∈ T.U, carried T.M T.E C = (G.part C).arms
  exceptions : missed T.M T.E T.U = missed N.M N.E N.U

variable {ι : Type}

structure GeometricStep (S : ι → Segment) (q : State ι) (d : ℕ)
    (G : Children.Family A N) (T : Source B)
    (H : Entry → Set ℝ) (J L : Entry × Entry → Set ℝ) : Prop where
  next : Next G T
  hulls : BaseIntervals G H
  transfer : Transfers G H J
  pairing : Pairings G H L
  bounded : ∃ R V, Bounded G H J L R V
  exclusive : ∀ b c p r, graphOf (links G) J (priorReading A) G.clockAt b c →
    graphOf (meetings G H) L G.clockAt G.clockAt p r → c ≠ p ∧ c ≠ r
  geometry : ∀ C ∈ T.U, IsRegion (area C) ∧ sides (area C) ≤ 32 ∧
    (protrusions T.M T.E C).ncard ≤ 2
  sidesFree : ∀ C ∈ T.U, ∀ s : Segment, points s ⊆ frontier (area C) →
    (contacts S q.free s).card ≤ 18 * (d + 2)
  cutsFree : ∀ C ∈ T.U, ∀ t, CutBound S q.free d ((T.m C).cutAt t)
  count : previousSize T + (links G).ncard + (meetings G H).ncard ≤
    476 * previousSize A + 28624 * T.M.ncard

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

noncomputable def change (G : Children.Family A N) (J : Entry × Entry → Set ℝ)
    (R V : Ranges) : System :=
  encode R V (graphOf (links G) J (priorReading A) G.clockAt)

noncomputable def fresh (G : Children.Family A N) (H : Entry → Set ℝ)
    (L : Entry × Entry → Set ℝ) (V : Ranges) : System :=
  encode V V (graphOf (meetings G H) L G.clockAt G.clockAt)

structure Projects (F : System) : Prop where
  walks : ∀ (P : System) (n : ℕ) (a b : Tick), journey (moved F P) (n+1) a b →
    ∃! e : Tick × Tick, F e.1 a ∧ F (other e.2) (other b) ∧ journey P (n+1) e.1 e.2

end Lax610153.Walks
end

-- Lax610153.Required
section
namespace Lax610153.Required

open Lax610153.Groups Lax610153.Copies Lax610153.TimeRanges Lax610153.Panels Lax610153.Fragments

open Lax610153.Predecessor Lax610153.Extensions Lax610153.Sweeps Lax610153.Walks

variable {B : Cell}

def discarded (A : Source B) : Set Rod :=
  (fun w : Stroke => w.tip.rod) '' missed A.M A.E A.U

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

abbrev Scores (m : ℕ) := Fin m → Tick → ℕ

variable {m : ℕ}

def invariant (b : ℕ) (X : ListOfWalks m) : Prop :=
  ∀ (a : Tick) (n : ℕ) (W : Finset (Fin m)), W.Nonempty →
    (∀ v ∈ W, X v a n) → n < b ^ (m - W.card)

/-- In a surviving old path all prefixes project. The test also checks
that these steps actually exist after restricting and moving the pairs. -/
def possible (F : Walks.System) (U : Systems m) (X : ListOfWalks m)
    (v : Fin m) (a : Tick) (n : ℕ) : Prop :=
  ∀ k, 0 < k → k ≤ n → (∃ y, journey (moved F (U v)) k a y) ∧
    ∃ x, F x a ∧ X v x k

structure Lengths (F : Walks.System) (U : Systems m) (X : ListOfWalks m)
    (p : Scores m) (winner : Tick → Fin m) : Prop where
  exact : ∀ v a n, n ≤ p v a ↔ possible F U X v a n
  best : ∀ v a, p v a ≤ p (winner a) a

def newAt (E : Walks.System) (a : ℕ → Tick) (i : ℕ) : Prop :=
  E (a i) (other (a (i+1))) ∨ E (other (a (i+1))) (a i)

def tests (b : ℕ) (E : Walks.System) (p : Scores m) (v : Fin m)
    (a : ℕ → Tick) (n : ℕ) : Prop :=
  ((Finset.range n).filter (newAt E a)).card < b ∧
  ∀ l r : ℕ, l ≤ r → r ≤ n → (∀ i, l ≤ i → i < r → ¬newAt E a i) →
    r-l ≤ p v (a l) ∧ r-l ≤ p v (other (a r))

def admitted (b : ℕ) (E : Walks.System) (p : Scores m)
    (U : Systems m) : ListOfWalks m :=
  fun v x n => ∃ a, a 0 = x ∧ follows (U v) n a ∧ tests b E p v a n

def excludes (E : Walks.System) (winner : Tick → Fin m) (U : Systems m) : Prop :=
  ∀ v a b, U v a b → (E a b ∨ E b a) → winner (other a) ≠ v ∧ winner (other b) ≠ v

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

def eligible {B : Cell} (A T : Source B) : Set Rod :=
  {j ∈ T.D \ T.M | j ∉ A.D ∧ j ∉ discarded T}

def losses {B : Cell} (A T : Source B) (V : Ranges) (U : Systems m) (v : Fin m) :=
  {j ∈ eligible A T | ¬represented T V (U v) j}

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

abbrev Windows (m s : ℕ) (α : Type) :=
  Ranges → Scores m → (Tick → Fin m) → Tests m s α

structure Selection [LinearOrder α] (choose : Windows m s α)
    (G : Children.Family A N) (H : Entry → Set ℝ) (J L : Entry × Entry → Set ℝ)
    (old : Record A m s) (out : Record T m s) where
  scores : Scores m
  winner : Tick → Fin m
  lengths : Lengths (change G J old.R out.R) old.U old.X scores winner
  ties : ∀ v a, scores v a = scores (winner a) a → winner a ≤ v
  choice : Deletions.Choice m s α
  insertedPairs : out.U = inserted (change G J old.R out.R) (fresh G H L out.R)
    old.U winner (choose out.R scores winner) choice
  omitted : excludes (fresh G H L out.R) winner out.U
  walks : out.X = admitted (base s) (fresh G H L out.R) scores out.U

structure Progress [DecidableEq ι] (q r : State ι) (G : Children.Family A N)
    (H : Entry → Set ℝ) (J L : Entry × Entry → Set ℝ)
    (old : Record A m s) (out : Record T m s) : Prop where
  bounded : Bounded G H J L old.R out.R
  common : out.P = joined (change G J old.R out.R) old.P (fresh G H L out.R)
  projection : Projects (change G J old.R out.R)
  intervals : out.D.ncard ≤ old.D.ncard + 2 * (links G).ncard +
    (Lax610153.Transport.Live (meetings G H) L).ncard
  count : previousSize T + out.D.ncard ≤ old.D.ncard + 952 * previousSize A + 57248 * T.M.ncard
  retained : ∀ v j, represented A old.R (old.U v) j → j ∉ discarded T →
    represented T out.R (out.U v) j
  finite : ∀ v, (losses A T out.R out.U v).Finite
  loss : s * (∑ v, (losses A T out.R out.U v).ncard) ≤ (2*s + 5*m) * (q.free \ r.free).card
  events : ∀ j ∈ eligible A T, represented T out.R out.P j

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

/-- The word and block tests may depend on all the geometry and on the
version lengths and omission choices. They are not supplied by the level. -/
abbrev Policy (S : ι → Segment) (B : Cell) (m s : ℕ) (α : Type) :=
  ∀ h : Level S B m s, ℕ → ∀ N : Layout B, Children.Family h.A N →
    (Entry → Set ℝ) → (Entry × Entry → Set ℝ) → (Entry × Entry → Set ℝ) → Windows m s α

variable [DecidableEq ι] [LinearOrder α]

structure Advance (g : Rules ι) (policy : Policy S B m s α)
    (h : Level S B m s) (d : ℕ) (k : Level S B m s) : Prop where
  path : Relation.ReflTransGen (Step S B g d) h.q k.q
  stop : Stopped S B g d k.q
  keeps : h.A.D ⊆ k.A.D
  marks : h.A.M ⊆ k.A.M
  teeth : Rod.bar '' (k.A.D \ k.A.M) =
      Rod.bar '' (h.A.D \ h.A.M) ∪ S '' ((h.q.free : Set ι) \ (k.q.free : Set ι))
  result : (h = k ∧ Initial h.A h.book) ∨
    (∃ (N : Layout B) (G : Children.Family h.A N) (H : Entry → Set ℝ)
      (J L : Entry × Entry → Set ℝ), GeometricStep S k.q d G k.A H J L ∧
      Progress h.q k.q G H J L h.book k.book ∧
      Nonempty (Selection (policy h d N G H J L) G H J L h.book k.book))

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

def isolates {ι : Type} (S : ι → Segment) (T : Finset ι) (P : Region) (W : ℕ) :=
  ∃ (V : Set Region) (leaf : ι → Region), RegionTree W P V ∧ Set.InjOn leaf (T : Set ι) ∧
    ∀ i ∈ T, leaf i ∈ V ∧ points (S i) ⊆ interior (leaf i)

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

def short (P : Walks.System) (k : ℕ) := ∀ n a, follows P n a → n ≤ k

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

structure LocalMap (I : Set Tick) (f : Tick → Tick) : Prop where
  fixed : ∀ x ∈ I, ∀ y ∈ I, sameCopy (f x) (f y)
  read : ∃ c, Clock c ∧ ∀ x ∈ I, time (f x) = c (time x)

end Lax610153.ItineraryWindows
end

-- Lax610153.WindowTests
section
namespace Lax610153.WindowTests
end Lax610153.WindowTests
end

-- Lax610153.ReturnTests
section
namespace Lax610153.ReturnTests
end Lax610153.ReturnTests
end

-- Lax610153.BandMaps
section
namespace Lax610153.BandMaps

open Lax610153.TimeRanges Lax610153.Bands Lax610153.Walks Lax610153.Copies

open Lax610153.ItineraryWindows

def dom (P : Walks.System) := {x | ∃ y, P x y}

def domainCost (P : Walks.System) (z : ℕ) :=
  ∃ F : Set (Set Tick), F.Finite ∧ F.ncard ≤ z ∧ (∀ I ∈ F, Band I) ∧ ⋃₀ F = dom P

end Lax610153.BandMaps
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
end Lax610153.LocalStrips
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

variable [Fintype α]

end Lax610153.CycleOutput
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

def wholePart (C : Cycle s) (W : Set ℝ) :=
  W.Nonempty ∧ W.OrdConnected ∧ W ⊆ time '' C.base ∧
    ∀ z ∈ W, block C.h C.num s C.shift z ⊆ W

structure Regular (C : Cycle s) : Prop where
  band : Band C.base
  positive : 0 < C.len
  maps : ∀ i < C.len, LocalMap C.base (C.row i)
  unique : ∀ i < C.len, ∀ j < C.len, ∀ x ∈ C.base, ∀ y ∈ C.base,
    (C.row i x).1 = (C.row j y).1 → i = j ∧ x = y
  numbering : Numbering C.h C.num
  blocks : ∀ z ∈ time '' C.base, block C.h C.num s C.shift z ⊆ time '' C.base

noncomputable def transport (C : Cycle s) (W : Set ℝ) (F : Walks.System) : Cycle s :=
  { C with base := part C W, row := fun i x => mate F (C.row i x) }

def carries (C : Cycle s) (W : Set ℝ) (F : Walks.System) :=
  ∀ i < C.len, ∀ x ∈ part C W, F (C.row i x) (mate F (C.row i x)) ∧
    F (other (C.row i x)) (other (mate F (C.row i x)))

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

def onRing (R : Set (Cycle s)) (x : Tick) :=
  ∃ C ∈ R, occupies C C.base x

def protectedPairs (M : Layer s) : Walks.System :=
  fun x y => M.path x y ∨ ∃ C ∈ M.rings, guard C x y

def inRing (R : Set (Cycle s)) (n : ℕ) (a : ℕ → Tick) :=
  ∃ C ∈ R, n ≤ s*C.len ∧ follows (edges C C.base) n a

def certified (M : Layer s) (x : Tick) (n : ℕ) :=
  ∃ a, a 0 = x ∧ (follows M.path n a ∨ inRing M.rings n a)

structure Rings (r : Record A m s) (R : Set (Cycle s)) : Prop where
  finite : R.Finite
  regular : ∀ C ∈ R, Regular C
  inside : ∀ C ∈ R, ∀ i < C.len, ∀ x ∈ C.base, C.row i x ∈ states r
  sub : ∀ C ∈ R, ∀ x y, edges C C.base x y → r.P x y
  apart : ∀ C ∈ R, ∀ D ∈ R, ∀ x, occupies C C.base x → occupies D D.base x → C = D

structure Ready (r : Record A m s) (M : Layer s) (z : ℕ) : Prop where
  cycles : Rings r M.rings
  paired : Paired M.path
  sub : ∀ x y, M.path x y → r.P x y
  away : ∀ x y, M.path x y → ¬onRing M.rings x
  cost : domainCost M.path z
  count : M.rings.ncard ≤ z

def valid (r : Record A m s) (M : Fin m → Layer s) (z : ℕ) :=
  (∀ v, Ready r (M v) z) ∧ invariant (base s) (fun v => certified (M v))

end Lax610153.StripFamily
end

-- Lax610153.CycleDivision
section
namespace Lax610153.CycleDivision

open Lax610153.TimeRanges Lax610153.Walks Lax610153.Orientation Lax610153.Groups

open Lax610153.Predecessor Lax610153.Bands Lax610153.BandMaps Lax610153.ItineraryWindows

open Lax610153.Versions (Record base)

open Lax610153.CyclicStrip Lax610153.Availability Lax610153.ReturnBands Lax610153.Returns

open Lax610153.CycleRows Lax610153.PhaseCharts Lax610153.Traversals

open scoped Classical

variable {B : Cell} {A : Source B} {m s : ℕ}

open Lax610153.StripFamily Lax610153.Paths

abbrev Slice (s : ℕ) := Cycle s × Set ℝ

variable {F : Walks.System}

def saved (F : Walks.System) (p : Slice s) :=
  Regular (transport p.1 p.2 F) ∧ carries p.1 p.2 F

def piece (p : Slice s) := edges p.1 (part p.1 p.2)

structure Division (R : Set (Cycle s)) (F : Walks.System) (D : Set (Slice s)) : Prop where
  finite : D.Finite
  parent : ∀ p ∈ D, p.1 ∈ R
  whole : ∀ p ∈ D, wholePart p.1 p.2
  apart : ∀ p ∈ D, ∀ q ∈ D, p.1 = q.1 → ∀ z ∈ p.2, z ∈ q.2 → p = q
  cover : ∀ C ∈ R, ∀ z ∈ time '' C.base, ∃ W, (C,W) ∈ D ∧ z ∈ W
  opened : ∀ p ∈ D, ¬saved F p → short (moved F (piece p)) (s*p.1.len)

def openedSet (F : Walks.System) (D : Set (Slice s)) := {p ∈ D | ¬saved F p}

def active (M : Layer s) (F : Walks.System) (D : Set (Slice s)) : Walks.System :=
  fun x y => M.path x y ∨ ∃ p ∈ openedSet F D, piece p x y

end Lax610153.CycleDivision
end

-- Lax610153.MixedCost
section
namespace Lax610153.MixedCost

open Lax610153.TimeRanges Lax610153.Walks Lax610153.Orientation Lax610153.Groups

open Lax610153.Predecessor Lax610153.Bands Lax610153.BandMaps Lax610153.ItineraryWindows

open Lax610153.Versions (Record base)

open Lax610153.CyclicStrip Lax610153.Availability Lax610153.ReturnBands Lax610153.Returns

open Lax610153.CycleRows Lax610153.PhaseCharts Lax610153.Traversals

open scoped Classical

variable {B : Cell} {A : Source B} {m s : ℕ}

open Lax610153.CycleCosts Lax610153.CycleOutput Lax610153.StripBounds

open Lax610153.StripFamily Lax610153.Required

variable {T : Source B}

noncomputable def divisions (_r : Record A m s) (z a : ℕ) :=
  6 * (z * (base s)^m + (12*a + 3*A.U.ncard)) + z

noncomputable def pathRows (r : Record A m s) (u : Record T m s) (z a : ℕ) :=
  let k := (base s)^m
  (k+1)^2 * chartSize u (a + chartSize r (z + divisions r z a * (2*k)) + a)

noncomputable def repack (u : Record T m s) (t b : ℕ) :=
  let k := (base s)^m
  let y := chartSize u (2*t+b) + chartSize u b
  cycleCost s k y ((k+2)*y) + 2*pathCost u k (2*t) b y ((k+2)*y)

noncomputable def nextSize (r : Record A m s) (u : Record T m s) (z a e : ℕ) :=
  let t := pathRows r u z a
  let b := 2 * (chartSize u (2*e) + (24*(m*t) + 6*T.U.ncard))
  repack u t b + divisions r z a

noncomputable def missingPairs (r : Record A m s) (M : Fin m → Layer s) (v : Fin m) :=
  {j ∈ A.D \ A.M | ¬represented A r.R (protectedPairs (M v)) j}.ncard

end Lax610153.MixedCost
end

-- Lax610153.MixedUpdate
section
namespace Lax610153.MixedUpdate

open Lax610153.TimeRanges Lax610153.Walks Lax610153.Orientation Lax610153.Groups

open Lax610153.Predecessor Lax610153.Bands Lax610153.BandMaps Lax610153.ItineraryWindows

open Lax610153.Versions (Record base)

open Lax610153.CyclicStrip Lax610153.Availability Lax610153.ReturnBands Lax610153.Returns

open Lax610153.CycleRows Lax610153.PhaseCharts Lax610153.Traversals

open scoped Classical

variable {B : Cell} {A : Source B} {m s : ℕ}

open Lax610153.CycleDivision Lax610153.StripFamily Lax610153.MixedCost

open Lax610153.Required Lax610153.Deletions Lax610153.WindowTests

open Lax610153.Spines Lax610153.Combs Lax610153.LocalStrips

variable {ι : Type} {T : Source B}

def omission (F E : Walks.System) (M N : Fin m → Layer s) :=
  ∃ (D : Fin m → Set (Slice s)) (p : Scores m) (w : Tick → Fin m),
    let U := fun v => active (M v) F (D v)
    (∀ v, Division (M v).rings F (D v)) ∧
    Lengths F U (fun v => certified (M v)) p w ∧
    (∀ v x, p v x = p (w x) x → w x ≤ v) ∧
    (∀ v x y, E x y ∨ E y x → ∀ n,
      (n ≤ p v (other x) ↔ ∃ t, journey (moved F (U v)) n (other x) t) ∧
      (∀ t, journey (moved F (protectedPairs (M v))) n (other x) t → n ≤ p v (other x)))

structure Updated [DecidableEq ι] (q t : State ι) (r : Record A m s) (u : Record T m s)
    (F E : Walks.System) (M N : Fin m → Layer s) (budget : ℕ) : Prop where
  output : valid u N budget
  insertions : omission F E M N
  carried : ∀ v x y, moved F (protectedPairs (M v)) x y → protectedPairs (N v) x y
  retained : ∀ v j, represented A r.R (protectedPairs (M v)) j → j ∉ discarded T →
    represented T u.R (protectedPairs (N v)) j
  finite : ∀ v, (losses A T u.R (fun i => protectedPairs (N i)) v).Finite
  loss : s * (∑ v, (losses A T u.R (fun i => protectedPairs (N i)) v).ncard) ≤
    (4*s) * (q.free \ t.free).card
  charge : s * (∑ v, missingPairs u N v) ≤
    s * (∑ v, missingPairs r M v) + (4*s) * (q.free \ t.free).card +
      (s*m*64) * T.M.ncard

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

def rendered (r : Record A m s) (M : Fin m → Layer s) (V : Fin m → Set Strip) :=
  ∀ v, Tiling {x ∈ states r | ¬ onRing (M v).rings x} (M v).path (V v)

noncomputable def totalRows (M : Fin m → Layer s) (V : Fin m → Set Strip) :=
  ∑ v, ((locations (V v)).ncard + (slots (M v)).ncard)

noncomputable def size (r : Record A m s) (M : Fin m → Layer s) (V : Fin m → Set Strip) :=
  previousSize A + r.D.ncard + totalRows M V

def rowFactor (m k : ℕ) := 1 + m * ((k+1)^2 * (24 * (1 + 2*k + 2) + 12) + k)

def chartCoefficient (c : ℕ) := 24 * (c + 2) + 6

/-- The free third variable is the walk cap. All exponents here are constant. -/
def updateFactor (m s k : ℕ) :=
  let divisionCoefficient := 6 * (k + (12 + 3)) + 1
  let sourceCoefficient := chartCoefficient (1 + divisionCoefficient * (2 * k))
  let rowsCoefficient := (k + 1) ^ 2 * chartCoefficient (1 + sourceCoefficient + 1)
  let insertionCoefficient := 2 * (chartCoefficient 2 + (24 * (m * rowsCoefficient) + 6))
  let overlayCoefficient :=
    chartCoefficient (2 * rowsCoefficient + insertionCoefficient) + chartCoefficient insertionCoefficient
  let bankCoefficient := 2 * (overlayCoefficient + 2 * ((k + 2) * overlayCoefficient))
  let cycleCoefficient := (2 * s * (k + 1) + 1) * bankCoefficient * (s * (k + 1))
  let formalCoefficient := 2 * rowsCoefficient +
    2 * (chartCoefficient insertionCoefficient + 4 * (4 * s * (k + 1) + 2) * bankCoefficient)
  let residualCoefficient := 48 * (formalCoefficient + 2 * cycleCoefficient + 2) + 24
  let pathCoefficient :=
    (base s * (k + 1) + 1) ^ 2 * (24 * (residualCoefficient + 2 * cycleCoefficient + 2) + 12)
  cycleCoefficient + 2 * pathCoefficient + divisionCoefficient

def levelFactor (m s k : ℕ) := 57248 + updateFactor m s k * 85872

def fullFactor (m s k : ℕ) := rowFactor m k * (levelFactor m s k * 2)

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

def presents (r : Record A m s) (X : Sheet m s) :=
  valid r X.layers (2*totalRows X.layers X.paths) ∧ rendered r X.layers X.paths

noncomputable def Q (r : Record A m s) (X : Sheet m s) :=
  RowAccounting.size r X.layers X.paths

variable [DecidableEq ι] [LinearOrder α]

def followsLevel (h k : Level S B m s) (d : ℕ) (X Y : Sheet m s) :=
  (h = k ∧ Initial h.A h.book ∧ X = Y) ∨
  ∃ (N : Layout B) (G : Children.Family h.A N) (H : Entry → Set ℝ) (J K : Entry × Entry → Set ℝ),
    GeometricStep S k.q d G k.A H J K ∧
    Progress h.q k.q G H J K h.book k.book ∧
    Updated h.q k.q h.book k.book (change G J h.book.R k.book.R) (fresh G H K k.book.R)
      X.layers Y.layers (nextSize h.book k.book (2*totalRows X.layers X.paths)
        (links G).ncard (meetings G H).ncard) ∧
    Q k.book Y ≤ fullFactor m s ((base s)^m) * (Q h.book X + k.A.M.ncard)

end Lax610153.StripSchedule
end

-- Lax610153.BandRegions
section
namespace Lax610153.BandRegions
end Lax610153.BandRegions
end

-- Lax610153.WholeStrips
section
namespace Lax610153.WholeStrips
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

def protectedAt (r : Record A m s) (X : Sheet m s) (v : Fin m) (j : Rod) :=
  represented A r.R (protectedPairs (X.layers v)) j

end Lax610153.SweepCharges
end

-- Lax610153.GroupSweep
section
namespace Lax610153.GroupSweep

open Lax610153.Definitions Lax610153.Regions Lax610153.Ranking Lax610153.Spines

open Lax610153.SweepCharges Lax610153.SegmentTrees

variable {ι : Type} {B : Box ℝ}

structure Swept (S : ι → Segment) (V : Finset ι) (k d : ℕ) (P : Region) : Prop where
  shape : IsRegion P
  price : sides P ≤ k
  sweep : ∃ U : Set Region, (∀ R ∈ U, IsRegion R ∧ R ⊆ P ∧ sides R ≤ k) ∧
    (∀ R ∈ U, ∀ T ∈ U, R ⊆ T ∨ T ⊆ R) ∧
    (∃ Z : Set ℝ, Z.Countable ∧ ∀ p ∈ interior P, p.1 ∉ Z → p.2 ∉ Z →
      ∃ R ∈ U, p ∈ frontier R) ∧
    ∀ R ∈ U, ∃ E : Finset ι, E.card ≤ k*d ∧ ∀ i ∈ V, i ∉ E → respects (S i) R

structure Packed (B : Box ℝ) (S : ι → Segment) (V : Finset ι) (k d : ℕ)
    (F : Finset Region) : Prop where
  sweep : ∀ P ∈ F, Swept S V k d P
  connected : ∀ P ∈ F, IsConnected (interior P)
  cover : (⋃ P ∈ F, P) = boxSet B
  apart : (F : Set Region).PairwiseDisjoint interior
  located : ∀ i ∈ V, ∃ P ∈ F, points (S i) ⊆ interior P

end Lax610153.GroupSweep
end

-- Lax610153.PartialDissection
section
namespace Lax610153.PartialDissection

open Lax610153.Definitions Lax610153.Regions Lax610153.Ranking

open Lax610153.Spines Lax610153.SegmentTrees

open scoped Classical

/-- A reflex corner has exactly one missing local quadrant. -/
def reflexAt (P : Region) (p : Point) : Prop :=
  ∃ r u : Bool, ¬ quadrant P p r u ∧
    ∀ r' u', (r', u') ≠ (r, u) → quadrant P p r' u'

variable {ι : Type}

structure GroupState (B : Box ℝ) (S : ι → Segment) (V : Finset ι) (G : ℕ)
    (F : Finset Region) (a : ℕ) (H : Set Region) (old M : Finset Point) : Prop where
  tree : RegionTree (10^100*G^8) (boxSet B) H
  finite : H.Finite
  located : ∀ i ∈ V, ∃ P ∈ H, points (S i) ⊆ interior P
  mark : ∀ Q ∈ F, ∃ x ∈ M, x ∈ interior Q
  small : old.card ≤ a
  within : ∀ x ∈ old, x ∈ interior (boxSet B)
  leaves : ∀ P ∈ H, IsRegion P ∧ sides P ≤ 512*G^2 ∧
    {p | reflexAt P p}.ncard ≤ 2*G ∧
    (M.filter (· ∈ interior P)).card ≤ G ∧
    (∀ p ∈ interior (boxSet B), reflexAt P p → p ∈ old)

def CurrentGroups (B : Box ℝ) (S : ι → Segment) (V : Finset ι) (G : ℕ)
    (F : Finset Region) (a : ℕ) := ∃ H old M, GroupState B S V G F a H old M

end Lax610153.PartialDissection
end

-- Lax610153.ScaleCuts
section
namespace Lax610153.ScaleCuts

def weighted (d x : List ℕ) : ℕ := (List.zipWith (· * ·) d x).sum

/-- Each prefix uses L² marks. The memory counts earlier corners.
The next scale has at most two groups per row. -/
def Quotas (L K : ℕ) : ℕ → List ℕ → List ℕ → Prop
  | _, [_], [0] => True
  | a, q :: r :: qs, p :: ps =>
    L^2 * p ≤ a + 2*r ∧ Quotas L K (a + 8*K^2*(2*q+p)) (r :: qs) ps
  | _, _, _ => False

/-- Row exceptions, free segments hitting group boundaries, and
exceptions at chosen prefixes. No row cost is paid at the frame. -/
def loss (K : ℕ) (q d p : List ℕ) (boundary : ℕ) : ℕ :=
  4 * q.tail.sum + boundary + K * weighted d p

end Lax610153.ScaleCuts
end

-- Lax610153.ScaleHistory
section
namespace Lax610153.ScaleHistory

open Lax610153.Groups Lax610153.Spines Lax610153.Combs Lax610153.Levels

open Lax610153.StripSchedule Lax610153.Deletions Lax610153.Versions

variable {ι α : Type} {S : ι → Segment} {B : Cell} {m s : ℕ}

/-- The dyadic spine charge pairs the actual thresholds with actual visits
and omits the first, empty system. -/
noncomputable def historySpineCharge (visits : List (Level S B m s × Sheet m s))
    (thresholds : List ℕ) : ℕ :=
  (List.zipWith (fun d p => d * p.1.A.M.ncard) thresholds.tail visits.tail).sum

noncomputable def rowCounts (visits : List (Level S B m s × Sheet m s)) : List ℕ :=
  visits.map fun p => Q p.1.book p.2

/-- One cap controls both prefix complexity and the price per unit
of threshold, allowing the same tiling to be used at the last visit. -/
def sweepLimit (m s r : ℕ) := (r * (m*s*(base s)^m))^3

variable [DecidableEq ι] [LinearOrder α]

/-- A trail with its ordered list of common levels and corresponding
strip sheets. Visits include the first and last level. -/
inductive TrailHistory (g : Rules ι) (policy : Policy S B m s α) :
    Level S B m s → Sheet m s → List ℕ → Level S B m s → Sheet m s → ℕ →
      List (Level S B m s × Sheet m s) → Prop
  | nil {h : Level S B m s} {X : Sheet m s} :
      presents h.book X → TrailHistory g policy h X [] h X 0 [(h,X)]
  | cons {h k t : Level S B m s} {X Y Z : Sheet m s} {d total : ℕ} {ds : List ℕ}
      {visits : List (Level S B m s × Sheet m s)} :
      presents h.book X → Advance g policy h d k → followsLevel h k d X Y →
      TrailHistory g policy k Y ds t Z total visits →
      TrailHistory g policy h X (d :: ds) t Z (k.A.M.ncard + total) ((h,X) :: visits)

end Lax610153.ScaleHistory
end

-- Lax610153.CutClaims
section
namespace Lax610153.CutClaims

open Lax610153.Definitions Lax610153.Regions Lax610153.Spines Lax610153.Groups

open Lax610153.Levels Lax610153.Combs Lax610153.StripSchedule Lax610153.ScaleHistory

open Lax610153.GroupSweep Lax610153.SegmentTrees Lax610153.SweepCharges

open Lax610153.PartialDissection Lax610153.Lines

open Lax610153.Versions (base)

open Lax610153.ScaleCuts (Quotas weighted)

open scoped Classical

section

variable {ι : Type} {S : ι → Segment} {V : Finset ι} {k d G : ℕ} {P : Region}

end

variable {ι α : Type} [DecidableEq ι] [LinearOrder α]

variable {S : ι → Segment} {B : Cell} {ds : List ℕ} {total : ℕ}

variable {m s : ℕ} {g : Rules ι} {policy : Policy S B m s α}

variable {first finish : Level S B m s} {X Z : Sheet m s}

variable {visits : List (Level S B m s × Sheet m s)}

variable {d L K c r a : ℕ} {V : Finset ι} {F : Finset Region}

/-- Lemma 4.4. -/
axiom acrossScales (size : proper B) (hm : 4 ≤ m) (hs : 4 ≤ s)
    (co : c = (m*s*(base s)^m)^32) (hc : 8 ≤ c)
    (cap : 48384*(base s)^m ≤ c) (hr : 4096 ≤ r) (group : r = (c^4)^8)
    (unit : K = sweepLimit m s r) (hk : 1 ≤ K) (room : 8*K^2 ≤ L)
    (scale : (c^4)^4*K^2 ≤ L)
    (hist : TrailHistory g policy first X ds finish Z total visits)
    (ratio : (d :: ds).IsChain (fun p q => p = L*q))
    (last : (d :: ds).getLast (List.cons_ne_nil _ _) = L) (floor : ∀ e ∈ d :: ds, L ≤ e)
    (v : Fin m) (input : Free S V B)
    (live : ∀ p ∈ visits, ∀ i ∈ V, (∃ j ∈ p.1.q.free, S j = S i) ∨
      ∃ j, protectedAt p.1.book p.2 v j ∧ j.bar = S i)
    (cur : CurrentGroups B S V (L^2) F a) (pack : Packed B S V K d F)
    (count : F.card ≤ 2*Q first.book X) :
    let γ := 16*K^2
    let C := c^4
    ∃ U ⊆ V, isolates S U (boxSet B) (10^100*(L^2)^8) ∧
      ∃ (p : List ℕ) (j : ℕ),
        Quotas L K a (rowCounts visits) p ∧
        C^4*j ≤ c * weighted ds (rowCounts visits).tail ∧
        let cost := Lax610153.ScaleCuts.loss K (rowCounts visits) (d::ds) p j
        V.card - U.card ≤ cost ∧
        C^2*γ*cost ≤ d*(γ*c*Q first.book X+a) + γ*C*historySpineCharge visits (d::ds) ∧
        ((a = 0 ∧ Q first.book X ≤ c ∧
          (∀ p, visits[1]? = some p → 1 ≤ p.1.A.M.ncard)) →
          C^2*γ*cost ≤ γ*C*historySpineCharge visits (d::ds))

end Lax610153.CutClaims
end
