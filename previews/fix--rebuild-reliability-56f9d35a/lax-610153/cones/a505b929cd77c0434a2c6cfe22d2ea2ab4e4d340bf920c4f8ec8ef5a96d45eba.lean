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
import Mathlib.Logic.Relation
import Mathlib.Order.Interval.Set.Disjoint
import Mathlib.Topology.Connected.Basic
import Mathlib.Topology.Instances.Real.Lemmas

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
