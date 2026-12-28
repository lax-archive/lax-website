-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Data.Fin.Basic
import Mathlib.Data.Finset.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Pairwise
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Finset.Prod
import Mathlib.Data.Finset.Sort
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Int.Interval
import Mathlib.Data.List.Dedup
import Mathlib.Data.List.Lex
import Mathlib.Data.Nat.Basic
import Mathlib.Data.Nat.Log
import Mathlib.Data.Prod.Lex
import Mathlib.Data.Rat.Cast.Order
import Mathlib.Data.Rat.Floor
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Card
import Mathlib.Logic.Relation
import Mathlib.Order.Hom.Basic
import Mathlib.Order.Interval.Set.Disjoint
import Mathlib.Topology.Connected.Basic
import Mathlib.Topology.Instances.Real.Lemmas
import Mathlib.Topology.Order.DenselyOrdered

-- Lax610153.BitTree
section
namespace Lax610153.BitTree

inductive T where
  | z
  | p (a b : T)
  deriving DecidableEq, Repr

def size : T → ℕ
  | .z => 1
  | .p a b => 1 + size a + size b

def flag (b : Bool) : T := if b then .p .z .z else .z

inductive Prog where
  | skip
  | zero
  | fst
  | snd
  | comp (f g : Prog)
  | pair (f g : Prog)
  | test (c y n : Prog)
  | loop (body : Prog)
  deriving Repr

/-- Time is a budget. Only the two projections require a nonleaf.
A conditional is strict in the guard and runs just the selected branch. -/
inductive Eval : Prog → T → T → ℕ → Prop where
  | skip (x) : Eval .skip x x (size x + 1)
  | zero (x) : Eval .zero x .z (size x + 1)
  | fst (a b) : Eval .fst (.p a b) a (size a + size b + 2)
  | snd (a b) : Eval .snd (.p a b) b (size a + size b + 2)
  | comp {f g x y out i j} : Eval f x y i → Eval g y out j → Eval (.comp f g) x out (i+j+1)
  | pair {f g x a b i j} : Eval f x a i → Eval g x b j →
      Eval (.pair f g) x (.p a b) (i+j+size x+size a+size b+1)
  | yes {c y n x a b out i j} : Eval c x (.p a b) i → Eval y x out j →
      Eval (.test c y n) x out (i+j+size x+size (.p a b)+1)
  | no {c y n x out i j} : Eval c x .z i → Eval n x out j →
      Eval (.test c y n) x out (i+j+size x+size .z+1)
  | stop {f x out i} : Eval f x (.p .z out) i → Eval (.loop f) x out (i+1)
  | more {f x y out i j} : Eval f x (.p (.p .z .z) y) i → Eval (.loop f) y out j →
      Eval (.loop f) x out (i+j+1)
  | weaken {f x y i j} : Eval f x y i → i ≤ j → Eval f x y j

end Lax610153.BitTree
end

-- Lax610153.Computing
section
namespace Lax610153.Computing

open Lax610153.BitTree

class Data (A : Type) where
  Rep : A → T → Prop

export Data (Rep)

instance : Data Bool := ⟨fun b t => flag b = t⟩

def unary : ℕ → T
  | 0 => .z
  | n+1 => .p .z (unary n)

instance : Data ℕ := ⟨fun n t => unary n = t⟩

instance (n : ℕ) : Data (Fin n) := ⟨fun i t => unary i.val = t⟩

structure Bin where
  val : ℕ
  deriving DecidableEq, Repr

def binary (n : ℕ) : T :=
  if h : n = 0 then .z
  else .p (flag (decide (n%2=1))) (binary (n/2))
termination_by n
decreasing_by exact Nat.div_lt_self (Nat.pos_of_ne_zero h) (by decide)

instance : Data Bin := ⟨fun n t => binary n.val = t⟩

instance {A B : Type} [Data A] [Data B] : Data (A × B) :=
  ⟨fun u t => ∃ a b, Rep u.1 a ∧ Rep u.2 b ∧ t = .p a b⟩

def seqCode {A : Type} [Data A] : List A → T → Prop
  | [], t => t = .z
  | a::l, t => ∃ x y, Rep a x ∧ seqCode l y ∧ t = .p x y

instance {A : Type} [Data A] : Data (List A) := ⟨seqCode⟩

instance {A : Type} [Data A] : Data (Finset A) :=
  ⟨fun S t => ∃ l : List A, l.Nodup ∧ (∀ a, a ∈ l ↔ a ∈ S) ∧ seqCode l t⟩

variable {I J : Type} {A : I → Type} [∀ i, Data (A i)]

end Lax610153.Computing

namespace Lax610153.Computing

open Lax610153.BitTree

end Lax610153.Computing

namespace Lax610153.Computing

end Lax610153.Computing
end

-- Lax263307.WeightedIndependentSet
section
namespace Lax263307.WeightedIndependentSet

/-- Total weight of a vertex set. -/
def weight {n : ℕ} (w : Fin n → ℚ) (I : Finset (Fin n)) : ℚ :=
  ∑ v ∈ I, w v

end Lax263307.WeightedIndependentSet
end

-- Lax610153.Ranking
section
namespace Lax610153.Ranking

abbrev Key := ℚ ×ₗ (ℕ ×ₗ ℕ)

def startKey (allowTouch : Bool) (x : ℚ) (id : ℕ) : Key :=
  toLex (x, toLex ((if allowTouch then 1 else 0), id))

def endKey (allowTouch : Bool) (x : ℚ) (id : ℕ) : Key :=
  toLex (x, toLex ((if allowTouch then 0 else 1), id))

/-- Zero-based rank in a finite ordered set. -/
def rank {α : Type*} [LinearOrder α] (s : Finset α) (a : α) : ℕ :=
  (s.filter (fun x => x < a)).card

structure Interval (α : Type*) where
  lo : α
  hi : α

structure Box (α : Type*) where
  x : Interval α
  y : Interval α

def axisKeys {n : ℕ} (a : Bool) (p : Fin n → Interval ℚ) : Finset Key :=
  (Finset.univ.image fun i : Fin n => startKey a (p i).lo i.val) ∪
  (Finset.univ.image fun i : Fin n => endKey a (p i).hi i.val)

def rankAxis {n : ℕ} (a : Bool) (p : Fin n → Interval ℚ) (i : Fin n) : Interval ℕ :=
  ⟨rank (axisKeys a p) (startKey a (p i).lo i.val),
   rank (axisKeys a p) (endKey a (p i).hi i.val)⟩

def rankBox {n : ℕ} (a : Bool) (R : Fin n → Box ℚ) (i : Fin n) : Box ℕ :=
  ⟨rankAxis a (fun j => (R j).x) i, rankAxis a (fun j => (R j).y) i⟩

def separatedBy {α : Type*} (before : α → α → Prop) (A B : Box α) : Prop :=
  before A.x.hi B.x.lo ∨ before B.x.hi A.x.lo ∨
  before A.y.hi B.y.lo ∨ before B.y.hi A.y.lo

end Lax610153.Ranking
end

-- Lax610153.Definitions
section
namespace Lax610153.Definitions

open Lax610153.Ranking

abbrev Family (n : ℕ) := Finset (Fin n)

abbrev Point := ℝ × ℝ

abbrev Region := Set Point

def proper {α : Type} [LT α] (B : Box α) : Prop :=
  B.x.lo < B.x.hi ∧ B.y.lo < B.y.hi

/-- Closed rectangles may be segments or points. The interior-intersection
convention requires positive width and height. -/
def validBox {α : Type} [LT α] [LE α] (touch : Bool) (B : Box α) : Prop :=
  if touch then proper B else B.x.lo ≤ B.x.hi ∧ B.y.lo ≤ B.y.hi

def occupied (touch : Bool) (B : Box ℚ) : Region :=
  if touch then Set.Ioo (B.x.lo : ℝ) B.x.hi ×ˢ Set.Ioo (B.y.lo : ℝ) B.y.hi
  else Set.Icc (B.x.lo : ℝ) B.x.hi ×ˢ Set.Icc (B.y.lo : ℝ) B.y.hi

variable {n : ℕ}

def Independent (touch : Bool) (R : Fin n → Box ℚ) (S : Family n) : Prop :=
  (S : Set (Fin n)).PairwiseDisjoint (fun i => occupied touch (R i))

def graph (B : Fin n → Box ℕ) : SimpleGraph (Fin n) where
  Adj i j := i ≠ j ∧ ¬ separatedBy (· < ·) (B i) (B j)
  symm := ⟨by
    intro i j h
    refine ⟨h.1.symm, fun h' => h.2 ?_⟩
    rcases h' with h' | h' | h' | h'
    · exact Or.inr (Or.inl h')
    · exact Or.inl h'
    · exact Or.inr (Or.inr (Or.inr h'))
    · exact Or.inr (Or.inr (Or.inl h'))⟩
  loopless := ⟨fun _ h => h.1 rfl⟩

instance (B : Fin n → Box ℕ) : DecidableRel (graph B).Adj := by
  intro i j
  change Decidable (i ≠ j ∧ ¬ separatedBy (· < ·) (B i) (B j))
  unfold separatedBy
  infer_instance

end Lax610153.Definitions
end

-- Lax610153.Mask
section
namespace Lax610153.Mask

open Lax610153.Definitions

def subset (n m : ℕ) : Family n :=
  Finset.univ.filter fun i => m.testBit i.val

end Lax610153.Mask
end

-- Lax610153.CodeLength
section
namespace Lax610153.CodeLength

open Lax610153.BitTree Lax610153.Computing

class Width (A : Type) where
  len : A → ℕ

export Width (len)

end Lax610153.CodeLength
end

-- Lax610153.Records
section
namespace Lax610153.Records

open Lax610153.BitTree Lax610153.Computing Lax610153.CodeLength Lax610153.Ranking

def ratFields (x : ℚ) := (decide (x.num < 0), Bin.mk x.num.natAbs, Bin.mk x.den)

instance : Data ℚ := ⟨fun q => Rep (ratFields q)⟩

def boxFields {A : Type} (R : Box A) := (R.x.lo, R.x.hi, R.y.lo, R.y.hi)

instance {A : Type} [Data A] : Data (Box A) := ⟨fun R => Rep (boxFields R)⟩

end Lax610153.Records

namespace Lax610153.Records

open Lax610153.Computing Lax610153.CodeLength Lax610153.Ranking

end Lax610153.Records
end

-- Lax610153.CappedWidth
section
namespace Lax610153.CappedWidth

/-- Multiply with both inputs and the result bounded by the cap. -/
def cappedMul (cap a b : ℕ) : ℕ :=
  min cap (min cap a * min cap b)

/-- Repeated squaring with saturation after every product. -/
def cappedPow (cap base exponent : ℕ) : ℕ :=
  if zero : exponent = 0 then min cap 1
  else
    let half := cappedPow cap base (exponent / 2)
    let square := cappedMul cap half half
    if exponent % 2 = 0 then square else cappedMul cap square base
termination_by exponent
decreasing_by exact Nat.div_lt_self (Nat.pos_of_ne_zero zero) (by decide)

end Lax610153.CappedWidth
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

-- Lax610153.Refinement
section
namespace Lax610153.Refinement
end Lax610153.Refinement
end

-- Lax610153.TimeRanges
section
namespace Lax610153.TimeRanges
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
end Lax610153.Intervals
end

-- Lax610153.Orientation
section
namespace Lax610153.Orientation
end Lax610153.Orientation
end

-- Lax610153.Availability
section
namespace Lax610153.Availability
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

variable {A T : Source B} {N : Layout B} {ι α : Type}

end Lax610153.Versions
end

-- Lax610153.FastLift
section
namespace Lax610153.FastLift

def m (k : ℕ) : ℕ := 16 * (64 * k)

def s (k : ℕ) : ℕ := (m k)^2

def Z (k : ℕ) : ℕ := m k * s k * (Lax610153.Versions.base (s k)) ^ (m k)

def c (k : ℕ) : ℕ := (Z k)^32

def C (k : ℕ) : ℕ := (c k)^4

def groupSize (k : ℕ) : ℕ := (C k)^8

def H (k : ℕ) : ℕ := (groupSize k * Z k)^8

def gap (k : ℕ) : ℕ := 2 ^ Nat.clog 2 ((C k)^4 * H k)

def width (k : ℕ) : ℕ := (gap k)^130

end Lax610153.FastLift
end

-- Lax610153.BitStacks
section
namespace Lax610153.BitStacks
end Lax610153.BitStacks
end

-- Lax610153.DynamicProgram
section
namespace Lax610153.DynamicProgram

open Lax610153.Definitions Lax263307.WeightedIndependentSet

abbrev Descriptions (n : ℕ) := Finset (Family n × ℕ)

variable {n : ℕ} (D : Descriptions n) (W : ℕ) (G : SimpleGraph (Fin n))
  [DecidableRel G.Adj] (w : Fin n → ℚ)

def states : Finset (Family n) := (D.image Prod.fst).filter (· ≠ ∅)

def costs (X : Family n) : Finset ℕ := (D.filter (fun p => p.1 = X)).image Prod.snd

def cost (X : Family n) : ℕ :=
  if h : (costs D X).Nonempty then (costs D X).min' h else 0

def Compatible (X Y : Family n) : Prop :=
  Disjoint X Y ∧ ∀ i ∈ X, ∀ j ∈ Y, ¬ G.Adj i j

instance : DecidableRel (Compatible G) := by
  intro X Y
  unfold Compatible
  infer_instance

def Admissible (X : Family n) (C : Finset (Family n)) : Prop :=
  C.Nonempty ∧ (∀ Y ∈ C, Y ⊂ X) ∧ (C : Set (Family n)).Pairwise (Compatible G) ∧
  (∑ Y ∈ C, cost D Y) ≤ W

instance (X : Family n) : DecidablePred (Admissible D W G X) := by
  intro C
  unfold Admissible
  infer_instance

/-- Use the sorted indices to break ties deterministically. -/
def key (S : Family n) : ℚ ×ₗ List (Fin n) := toLex (weight w S, S.sort (· ≤ ·))

def best (F : Finset (Family n)) : Family n :=
  if h : F.Nonempty then (ofLex ((F.image (key w)).max' (h.image _))).2.toFinset else ∅

def exhaustive : Family n :=
  best w (Finset.univ.powerset.filter fun S : Family n => G.IsIndepSet S)

end Lax610153.DynamicProgram
end

-- Lax610153.Dissection
section
namespace Lax610153.Dissection
end Lax610153.Dissection
end

-- Lax610153.CellGrid
section
namespace Lax610153.CellGrid

open Lax610153.Definitions Lax610153.Regions Lax610153.Ranking

abbrev Site := ℤ × ℤ

end Lax610153.CellGrid
end

-- Lax610153.GridIndex
section
namespace Lax610153.GridIndex
end Lax610153.GridIndex
end

-- Lax610153.PlaneNet
section
noncomputable section

namespace Lax610153.PlaneNet

open Lax610153.CellGrid Lax610153.GridIndex Lax610153.Definitions

open scoped Classical

def west (p : Site) : Site := (p.1-1,p.2)

def south (p : Site) : Site := (p.1,p.2-1)

end Lax610153.PlaneNet
end

-- Lax610153.GridDescriptions
section
namespace Lax610153.GridDescriptions

open Lax610153.Definitions Lax610153.Regions Lax610153.Ranking Lax610153.CellGrid

open Lax610153.PlaneNet Lax610153.DynamicProgram

def scale (n : ℕ) : ℤ := (n:ℤ)+1

def lower (n : ℕ) : ℤ := -(scale n)

def upper (n : ℕ) : ℤ := (2*n:ℤ)*scale n

def block (a b : ℤ) : Finset ℤ :=
  (Finset.range (b+1-a).toNat).image fun j : ℕ => a+(j:ℤ)

def cells (n : ℕ) : Finset Site :=
  (block (lower n) (upper n-1)).product (block (lower n) (upper n-1))

def nodes (n : ℕ) : Finset Site :=
  (block (lower n) (upper n)).product (block (lower n) (upper n))

def bit (U : Finset Site) (p : Site) : ℤ := if p ∈ U then 1 else 0

def change (U : Finset Site) (p : Site) : ℤ :=
  (bit U p - bit U (west p)) - (bit U (south p) - bit U (west (south p)))

def count (n : ℕ) (U : Finset Site) : ℕ :=
  ∑ p ∈ nodes n, (change U p).natAbs

def halo (n : ℕ) (R : Box ℕ) : Finset Site :=
  (block ((R.x.lo:ℤ)*scale n-1) ((R.x.hi:ℤ)*scale n)).product
    (block ((R.y.lo:ℤ)*scale n-1) ((R.y.hi:ℤ)*scale n))

def contained {n : ℕ} (R : Fin n → Box ℕ) (U : Finset Site) : Family n :=
  Finset.univ.filter fun i => halo n (R i) ⊆ U

abbrev Code := Finset (Site × ℤ)

def alphabet (n : ℕ) : Code := (nodes n).product (block (-2:ℤ) 2)

def decode (n : ℕ) (D : Code) : Finset Site :=
  (cells n).filter fun p => (∑ e ∈ D, if e.1 ≤ p then e.2 else 0) = 1

def codes (n : ℕ) : ℕ → Finset Code
  | 0 => {∅}
  | j+1 => insert ∅ ((alphabet n).biUnion fun e => (codes n j).image (insert e))

def describe {n : ℕ} (R : Fin n → Box ℕ) (D : Code) : Family n × ℕ :=
  let U := decode n D
  (contained R U, count n U)

def atCost {n : ℕ} (R : Fin n → Box ℕ) (j : ℕ) : Descriptions n :=
  ((codes n j).image (describe R)).filter fun e => e.1 ≠ ∅ ∧ e.2 = j

def enumerate {n : ℕ} (R : Fin n → Box ℕ) (W : ℕ) : Descriptions n :=
  (Finset.range (W+1)).biUnion (atCost R)

end Lax610153.GridDescriptions
end

-- Lax610153.Tabulation
section
namespace Lax610153.Tabulation

open Finset Lax610153.Definitions Lax610153.DynamicProgram

abbrev Table (n : ℕ) := Finset (Family n × Family n)

variable {n : ℕ} (D : Descriptions n) (W : ℕ) (G : SimpleGraph (Fin n))
  [DecidableRel G.Adj] (w : Fin n → ℚ)

def generate : ℕ → ℕ → Finset (Finset (Family n))
  | 0, _ => {∅}
  | k+1, B => insert ∅ (((states D).filter (fun Y => cost D Y ≤ B)).biUnion fun Y =>
      (generate k (B - cost D Y)).image (fun C => insert Y C))

def lookup (T : Table n) (Y : Family n) : Family n :=
  (T.filter (fun p => p.1 = Y)).biUnion Prod.snd

def entry (T : Table n) (X : Family n) : Family n :=
  let children := (generate D (states D).card W).filter (Admissible D W G X)
  best w (X.image (fun i => {i}) ∪ children.image (fun C => C.biUnion (lookup T)))

def table : ℕ → Table n
  | 0 => ∅
  | k+1 =>
    let T := table k
    T ∪ ((states D).filter (fun X => X.card = k+1)).image
      (fun X => (X, entry D W G w T X))

/-- The executable entry point given finite descriptions. -/
def run : Family n :=
  if n < W then exhaustive G w else entry D W G w (table D W G w (n-1)) univ

end Lax610153.Tabulation
end

-- Lax610153.Algorithm
section
namespace Lax610153.Algorithm
end Lax610153.Algorithm
end

-- Lax610153.WeightedAlgorithm
section
namespace Lax610153.WeightedAlgorithm

open Lax610153.Definitions Lax610153.Ranking Lax610153.Algorithm

def commonDen {n : ℕ} (v : Fin n → ℚ) : ℕ := ∏ i, (v i).den

def integral {n : ℕ} (v : Fin n → ℚ) : Vector ℤ n :=
  let M : ℚ := commonDen v
  Vector.ofFn fun i => (M * v i).num

def cleared {n : ℕ} (v : Fin n → ℚ) : Fin n → ℚ :=
  let u := integral v
  fun i => (u.get i : ℚ)

end Lax610153.WeightedAlgorithm
end

-- Lax610153.BinaryTime
section
namespace Lax610153.BinaryTime

open Lax610153.BitTree Lax610153.Computing Lax610153.Ranking

variable {n : ℕ}

end Lax610153.BinaryTime

namespace Lax610153.BinaryTime

open Lax610153.BitTree Lax610153.BitStacks Lax610153.Computing

open Lax610153.Definitions Lax610153.Dissection Lax610153.WeightedAlgorithm

open Lax610153.Ranking Lax263307.WeightedIndependentSet

def accuracy (ε : ℚ) := max 1 ⌈1 / ε⌉₊

end Lax610153.BinaryTime

namespace Lax610153.BinaryTime

open Lax610153.Ranking Lax610153.Definitions Lax610153.Dissection

end Lax610153.BinaryTime
end

-- Lax610153.FastTime
section
namespace Lax610153.FastTime

open Lax610153.BitTree Lax610153.Computing Lax610153.Ranking Lax610153.Definitions

open Lax610153.BinaryTime Lax610153.WeightedAlgorithm

open Lax610153.GridDescriptions Lax610153.DynamicProgram Lax610153.Tabulation

def select {n : ℕ} (W : ℕ) (a : Bool) (B : Fin n → Box ℚ) (w : Fin n → ℚ) : Family n :=
  let R := rankBox a B
  let v := cleared w
  if n < W then exhaustive (graph R) v else run (enumerate R W) W (graph R) v

end Lax610153.FastTime
end

-- Lax610153.Faster
section
namespace Lax610153.Faster

open Lax610153.FastLift Lax610153.CappedWidth Lax610153.BinaryTime

open Lax610153.Definitions Lax610153.Ranking

/-- Compute the cap before taking the binary ceiling. -/
def boundary (n k e : ℕ) : ℕ :=
  let cap := n+1
  let p := cappedPow cap (Lax610153.Versions.base (s k)) (m k)
  let z := cappedMul cap p (m k * s k)
  let t := cappedPow cap z 8712
  cappedPow cap (2 ^ Nat.clog 2 t) e

def rectangles {n : ℕ} (ε : ℚ) (touch : Bool) (B : Fin n → Box ℚ)
    (w : Fin n → ℚ) : Family n :=
  FastTime.select (boundary n (accuracy ε) 130) touch B w

end Lax610153.Faster
end

-- Lax610153.WeightOperations
section
namespace Lax610153.WeightOperations

open Lax610153.Definitions Lax610153.DynamicProgram Lax610153.Tabulation

open Lax610153.GridDescriptions Lax610153.Ranking

variable {n : ℕ}

/-- Determine the traversal order without inspecting any weights. -/
def order (F : Finset (Family n)) : List (Family n) :=
  ((F.image (fun X => X.sort (· ≤ ·))).sort (· ≤ ·)).map List.toFinset

def scan (w : Fin n → ℚ) : List (Family n) → Family n × ℕ
  | [] => (∅, 0)
  | [a] => (a, 0)
  | a :: b :: xs =>
    let r := scan w (b :: xs)
    (if key w r.1 < key w a then a else r.1, r.2 + r.1.card + a.card + 1)

variable (D : Descriptions n) (W : ℕ) (G : SimpleGraph (Fin n))
  [DecidableRel G.Adj] (w : Fin n → ℚ)

def candidates (T : Table n) (X : Family n) : Finset (Family n) :=
  let children := (generate D (states D).card W).filter (Admissible D W G X)
  X.image (fun i => {i}) ∪ children.image (fun C => C.biUnion (lookup T))

def fill (T : Table n) (X : Family n) : Family n × ℕ :=
  scan w (order (candidates D W G T X))

def layers : ℕ → Table n × ℕ
  | 0 => (∅, 0)
  | k+1 =>
    let prev := layers k
    let S := (states D).filter (fun X => X.card = k+1)
    let row := fill D W G w prev.1
    (prev.1 ∪ S.image (fun X => (X, (row X).1)), prev.2 + ∑ X ∈ S, (row X).2)

def search (a : Bool) (B : Fin n → Box ℚ) : Family n × ℕ :=
  let R := rankBox a B
  let H := graph R
  if n < W then
    scan w (order (Finset.univ.powerset.filter fun S : Family n => H.IsIndepSet S))
  else
    let D := enumerate R W
    let rows := layers D W H w (n-1)
    let root := fill D W H w rows.1 Finset.univ
    (root.1, rows.2 + root.2)

end Lax610153.WeightOperations
end

-- Lax610153.WeightStages
section
namespace Lax610153.WeightStages

open Lax610153.Ranking Lax610153.Definitions Lax610153.Tabulation

open Lax610153.GridDescriptions

/-- Input already encoded on the ordinal grid, before endpoint ties
are broken. The sign convention allows any integer coordinate with this
magnitude, since a translation does not affect the ranking. -/
def smallGridBox (n : ℕ) (B : Box ℚ) : Prop :=
  let small := fun q : ℚ => q.den = 1 ∧ q.num.natAbs < 2*n
  small B.x.lo ∧ small B.x.hi ∧ small B.y.lo ∧ small B.y.hi

def rankInput {n : ℕ} (a : Bool) (B : Fin n → Box ℚ) :=
  (n, a, List.ofFn B)

def tableInput {n : ℕ} (W : ℕ) (R : Fin n → Box ℕ) (T : Table n) (X : Family n) :=
  (n, W, List.ofFn R, T, X)

def tableOutput {n : ℕ} (W : ℕ) (R : Fin n → Box ℕ) (T : Table n) (X : Family n) :=
  let D := enumerate R W
  (Lax610153.DynamicProgram.states D, WeightOperations.candidates D W (graph R) T X)

def controlInput {n : ℕ} (W : ℕ) (R : Fin n → Box ℕ) (T : Table n)
    (X : Family n) (layer : ℕ) (winner : Family n) :=
  (tableInput W R T X, layer, winner)

def controlOutput {n : ℕ} (W : ℕ) (R : Fin n → Box ℕ) (T : Table n)
    (X : Family n) (layer : ℕ) (winner : Family n) :=
  ((DynamicProgram.states (enumerate R W)).filter fun Y => Y.card = layer+1,
    insert (X,winner) T)

def maskInput {n : ℕ} (R : Fin n → Box ℕ) (m : ℕ) :=
  (n, List.ofFn R, Lax610153.Computing.Bin.mk m)

def maskOutput {n : ℕ} (R : Fin n → Box ℕ) (m : ℕ) :=
  let X := Lax610153.Mask.subset n m
  (Lax610153.Computing.Bin.mk (m+1), decide ((graph R).IsIndepSet X), X)

def choiceInput {n : ℕ} (A B : Family n) (less equal : Bool) :=
  (n, A, B, less, equal)

def choiceOutput {n : ℕ} (A B : Family n) (less equal : Bool) : Family n :=
  if less = true ∨ (equal = true ∧ A.sort (· ≤ ·) < B.sort (· ≤ ·)) then B else A

/-- One callback per table row, plus the root query. -/
def tableStageCount {n : ℕ} (D : DynamicProgram.Descriptions n) : ℕ :=
  1 + ∑ j ∈ Finset.range (n-1), ((DynamicProgram.states D).filter fun X => X.card = j+1).card

/-- Sum of the binary program allowances for rank preparation, candidate
construction, exhaustive masks, and index tie breaking. Scheduling and
tape assembly are external to this stage allowance. -/
def stageAllowance {n : ℕ} (R : Fin n → Box ℕ) (W rankPower rowPower maskPower choicePower : ℕ) : ℕ :=
  n^rankPower +
    if n < W then 2^n*(n^maskPower+n^choicePower)
    else tableStageCount (enumerate R W) *
      (n^(rowPower*W)+(n+n^(13*W))*n^choicePower)

end Lax610153.WeightStages
end

-- Lax610153.StageGuarantee
section
namespace Lax610153.StageGuarantee

open Lax610153.Definitions Lax610153.Ranking Lax610153.FastLift

open Lax263307.WeightedIndependentSet

open Lax610153.WeightStages Lax610153.GridDescriptions

open Lax610153.BitTree Lax610153.Computing Lax610153.Tabulation

open Lax610153.DynamicProgram

/-- A binary stage, including size bounds for both its tapes. -/
def StageTime {A B : Type} [Data A] [Data B] (p : Prog) (ticks : ℕ) (x : A) (y : B) : Prop :=
  ∀ t, Rep x t → ∃ out, Rep y out ∧ Eval p t out ticks ∧
    Lax610153.BitTree.size t + Lax610153.BitTree.size out ≤ 2*ticks

axiom stageBounds :
    ∃ (rank row mask choose control : Prog) (a b c d e C : ℕ),
    ∀ ε : ℝ, 0 < ε → ε < 1 →
      let k := ⌈1/ε⌉₊
      let W := width k
      ∀ {n : ℕ}, 2 ≤ n → ∀ (touch : Bool) (B : Fin n → Box ℚ) (w : Fin n → ℕ),
      (∀ i, validBox touch (B i)) → (∀ i, smallGridBox n (B i)) →
      let v := fun i => (w i : ℚ)
      let R := rankBox touch B
      let D := enumerate R W
      let run := Lax610153.WeightOperations.search W v touch B
      run.1 = Lax610153.Faster.rectangles (1/(k : ℚ)) touch B v ∧
      Independent touch B run.1 ∧
      (∀ U : Family n, Independent touch B U → (1-ε)*(weight v U : ℝ) ≤ weight v run.1) ∧
      StageTime rank (n^a) (rankInput touch B) (List.ofFn R) ∧
      (∀ X Y : Family n, ∀ lt eq : Bool,
        StageTime choose (n^d) (choiceInput X Y lt eq) (choiceOutput X Y lt eq)) ∧
      (n < W → ∀ j < 2^n, StageTime mask (n^c) (maskInput R j) (maskOutput R j)) ∧
      (W ≤ n → ∀ j (X : Family n),
        let prior := table D W (graph R) v j
        StageTime row (n^(b*W)) (tableInput W R prior X) (tableOutput W R prior X)) ∧
      (W ≤ n → ∀ (prior : Table n) (X : Family n) (j : ℕ) (winner : Family n),
        prior.card ≤ n^(13*W) → j ≤ n →
        StageTime control (n^(e*W)) (controlInput W R prior X j winner)
          (controlOutput W R prior X j winner)) ∧
      stageAllowance R W a b c d + ((n-1)+tableStageCount D)*n^(e*W) + run.2 ≤
        n^(2^(C*k*Nat.log 2 k))

end Lax610153.StageGuarantee
end
