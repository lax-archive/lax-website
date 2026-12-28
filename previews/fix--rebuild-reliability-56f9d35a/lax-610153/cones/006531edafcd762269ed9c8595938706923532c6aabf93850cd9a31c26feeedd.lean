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
import Mathlib.Order.Hom.Basic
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

structure Tip where
  rod : Rod
  high : Bool

def along (s : Segment) (x : ℝ) : Point :=
  if s.vertical then (s.level, x) else (x, s.level)

structure Stroke where
  tip : Tip
  len : ℝ
  pos : 0 < len

end Lax610153.Extensions
end

-- Lax610153.Lines
section
namespace Lax610153.Lines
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

end Lax610153.Panels
end

-- Lax610153.Banks
section
namespace Lax610153.Banks

open Lax610153.Definitions Lax610153.Extensions Lax610153.Regions

open Lax610153.Groups Lax610153.Patterns

def positive (i : Rod) (R : Cell) : Prop :=
  ∀ p ∈ boxSet R, i.bar.level ≤ coord p i.bar.vertical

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

-- Lax610153.Shapes
section
namespace Lax610153.Shapes
end Lax610153.Shapes
end

-- Lax610153.Sweeps
section
namespace Lax610153.Sweeps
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

def overlaps (U : Set (Set Cell)) (P : Set Cell → Set Rod)
    (V : Set (Set Cell)) (Q : Set Cell → Set Rod) : Set (Entry × Entry) :=
  {z | z.1 ∈ entries U P ∧ z.2 ∈ entries V Q ∧ physical z.1 = physical z.2 ∧
    (interior (port z.1.1 z.1.2) ∩ interior (port z.2.1 z.2.2)).Nonempty}

open Lax610153.Panels Lax610153.Arms

def common (z : Entry × Entry) : Set ℝ :=
  interior (port z.1.1 z.1.2) ∩ interior (port z.2.1 z.2.2)

/-- Physical coordinates carried between these two ports by actual
arms of the old drawing. The two support tests concern the same arm. -/
def sites (M : Set Rod) (E : Set Stroke) (z : Entry × Entry) : Set ℝ :=
  {t ∈ common z | ∃ w ∈ E, w.tip.rod ∉ M ∧ w.tip.rod.bar.level = t ∧
    z.1.2.label = w.tip.rod.label ∧ physical z.1 = (z.1.2, w.tip.high) ∧
    ∃ x, AtBase M w.tip.rod x ∧ supported w.tip x (area z.1.1) ∧
      supported w.tip x (area z.2.1)}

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

end Lax610153.Schedules
end

-- Lax610153.Pieces
section
namespace Lax610153.Pieces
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

end Lax610153.Copies
end

-- Lax610153.Transport
section
namespace Lax610153.Transport

open Lax610153.Transfer Lax610153.Schedules Lax610153.Copies

open Lax610153.Sweeps Lax610153.Extensions Lax610153.Groups

open Lax610153.Panels Lax610153.Arms

def Correspondence (f g : ℝ → ℝ) (H : Set ℝ) : Prop :=
  ∃ k : ℝ → ℝ, Clock k ∧ piecewise k ∧ (∀ t, k (f t) = g t) ∧
    Set.BijOn k (f '' H) (g '' H) ∧
    (H = ∅ ∨ ∃ a b c d : ℝ, a ≤ b ∧ c ≤ d ∧ f '' H = Set.Icc a b ∧ g '' H = Set.Icc c d)

structure CopyTransfer (M : Set Rod) (E E' : Set Stroke) (U V : Set (Set Cell))
    (P P' : Set Cell → Set Rod) (times times' : Set Cell → Stroke → ℝ)
    (read read' : Entry → ℝ → ℝ) (H : Entry × Entry → Set ℝ) : Prop where
  finite : (overlaps U P V P').Finite
  count : (overlaps U P V P').ncard ≤ 2 * U.ncard + 2 * V.ncard
  hull : ∀ z ∈ overlaps U P V P', Hull (sites M E z) (H z) ∧ H z ⊆ common z
  disjoint : ∀ z ∈ overlaps U P V P', ∀ y ∈ overlaps U P V P',
    physical z.1 = physical y.1 → z ≠ y → Disjoint (H z) (H y)
  maps : ∀ z ∈ overlaps U P V P', Correspondence (read z.1) (read' z.2) (H z)
  matching : PartialMatching (graphOf (overlaps U P V P') H read read')
  actual : ∀ w ∈ E, w.tip.rod ∉ M → ∀ x, AtBase M w.tip.rod x →
    ∀ C ∈ U, ∀ K ∈ V, supported w.tip x (area C) → supported w.tip x (area K) →
    ∃ v ∈ E', v.tip = w.tip ∧ ∃ i ∈ P C, i ∈ P' K ∧ i.label = w.tip.rod.label ∧
      graphOf (overlaps U P V P') H read read' ((C,i),times C w) ((K,i),times' K v)

end Lax610153.Transport
end
