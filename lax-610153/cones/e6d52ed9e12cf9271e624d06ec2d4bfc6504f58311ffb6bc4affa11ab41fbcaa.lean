-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Pairwise
import Mathlib.Data.Finset.Powerset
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

-- Lax263307.WeightedIndependentSet
section
namespace Lax263307.WeightedIndependentSet
end Lax263307.WeightedIndependentSet
end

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

abbrev Family (n : ℕ) := Finset (Fin n)

abbrev Point := ℝ × ℝ

abbrev Region := Set Point

def proper {α : Type} [LT α] (B : Box α) : Prop :=
  B.x.lo < B.x.hi ∧ B.y.lo < B.y.hi

def closed (B : Box ℕ) : Region :=
  Set.Icc (B.x.lo : ℝ) B.x.hi ×ˢ Set.Icc (B.y.lo : ℝ) B.y.hi

variable {n : ℕ}

end Lax610153.Definitions
end

-- Lax610153.DynamicProgram
section
namespace Lax610153.DynamicProgram
end Lax610153.DynamicProgram
end

-- Lax610153.Regions
section
namespace Lax610153.Regions

open Lax610153.Ranking Lax610153.Definitions

def boxSet (A : Box ℝ) : Region :=
  Set.Icc A.x.lo A.x.hi ×ˢ Set.Icc A.y.lo A.y.hi

def IsRegion (P : Region) : Prop :=
  ∃ (k : ℕ) (A : Fin k → Box ℝ), (∀ i, proper (A i)) ∧ P = ⋃ i, boxSet (A i)

def IsDisk (P : Region) : Prop :=
  IsRegion P ∧ ∃ γ : ℝ → Point, ContinuousOn γ (Set.Icc 0 1) ∧ γ 0 = γ 1 ∧
    Set.InjOn γ (Set.Ico 0 1) ∧ γ '' Set.Icc 0 1 = frontier P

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

def IsFrame {n : ℕ} (B : Fin n → Box ℕ) (F : Region) : Prop :=
  (∃ A : Box ℝ, proper A ∧ F = boxSet A) ∧ ∀ i, closed (B i) ⊆ interior F

end Lax610153.Regions
end

-- Lax610153.Dissection
section
namespace Lax610153.Dissection

open Lax610153.Ranking Lax610153.Definitions Lax610153.Regions

open Lax610153.DynamicProgram Lax263307.WeightedIndependentSet

variable {n : ℕ} (B : Fin n → Box ℕ) (W : ℕ)

/-- Strict containment of the entire ranked closed rectangle. -/
noncomputable def inside (P : Region) : Family n := by
  classical
  exact Finset.univ.filter (fun i => closed (B i) ⊆ interior P)

end Lax610153.Dissection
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

-- Lax610153.Shells
section
namespace Lax610153.Shells

open Lax610153.Definitions Lax610153.Regions Lax610153.Ranking

open Lax610153.Spines

def coordinates (I : Interval ℝ) : Set ℝ := {I.lo,I.hi,(I.lo+I.hi)/2}

structure ShellFamily {n : ℕ} (R : Fin n → Box ℕ) (S : Family n)
    (F : Region) (Q : Fin n → Box ℝ) : Prop where
  size : ∀ i, proper (Q i)
  encloses : ∀ i, closed (R i) ⊆ interior (boxSet (Q i))
  inside : ∀ i, boxSet (Q i) ⊆ interior F
  separate : (S : Set (Fin n)).PairwiseDisjoint (fun i => boxSet (Q i))
  x : (S : Set (Fin n)).PairwiseDisjoint (fun i => coordinates (Q i).x)
  y : (S : Set (Fin n)).PairwiseDisjoint (fun i => coordinates (Q i).y)

noncomputable def central (Q : Box ℝ) (ok : proper Q) (vertical : Bool) : Segment :=
  if vertical then ⟨true,Q.y.lo,Q.y.hi,(Q.x.lo+Q.x.hi)/2,ok.2⟩
  else ⟨false,Q.x.lo,Q.x.hi,(Q.y.lo+Q.y.hi)/2,ok.1⟩

end Lax610153.Shells
end

-- Lax610153.ShellWindows
section
namespace Lax610153.ShellWindows
end Lax610153.ShellWindows
end

-- Lax610153.PreparedShells
section
noncomputable section

namespace Lax610153.PreparedShells

open Lax610153.Definitions Lax610153.Ranking Lax610153.Regions

open Lax610153.Spines Lax610153.Shells Lax610153.SegmentTrees Lax610153.ShellWindows

open scoped Classical

variable {n : ℕ}

structure Passage {R : Fin n → Box ℕ} {V : Family n} {F : Region} {Q : Fin n → Box ℝ}
    (h : ShellFamily R V F Q) (b : Fin n → Bool) (T U : Family n) (s : Segment) : Prop where
  sub : U ⊆ V
  meet : ∀ i ∈ V, i ∈ U ↔ (points s ∩ boxSet (Q i)).Nonempty
  span : ∀ i ∈ U, if s.vertical then s.lo ≤ (Q i).y.lo ∧ (Q i).y.hi ≤ s.hi
    else s.lo ≤ (Q i).x.lo ∧ (Q i).x.hi ≤ s.hi
  hits : (T.filter fun i => (points s ∩ points (central (Q i) (h.size i) (b i))).Nonempty).card ≤ 1

end Lax610153.PreparedShells
end

-- Lax610153.DiskCuts
section
noncomputable section

namespace Lax610153.DiskCuts

open Lax610153.Definitions Lax610153.Ranking Lax610153.Regions

open Lax610153.Spines Lax610153.Shells Lax610153.SegmentTrees

open Lax610153.PreparedShells Lax610153.Dissection

open scoped Classical

variable {n : ℕ} {R : Fin n → Box ℕ} {V : Family n} {F : Region} {Q : Fin n → Box ℝ}

def fresh (V : Family n) (Q : Fin n → Box ℝ) (P : Region) : Family n :=
  V.filter fun i => boxSet (Q i) ⊆ interior P

/-- One partition. A child may already be a leaf enclosing the
ranked rectangle even when it does not contain its entire shell.
Every charged shell has a point outside all open children. -/
structure Partition (R : Fin n → Box ℕ) (Q : Fin n → Box ℝ)
    (W cap : ℕ) (P : Region) (X U D : Family n)
    (children : Finset Region) (Y : Region → Family n) : Prop where
  ne : children.Nonempty
  sub : ∀ K ∈ children, K ⊆ P
  cover : ∀ p ∈ P, ∃ K ∈ children, p ∈ K
  apart : (children : Set Region).PairwiseDisjoint interior
  disks : ∀ K ∈ children, IsDisk K
  cost : sides P + (∑ K ∈ children, sides K) ≤ W
  survive : X \ (U \ D) ⊆ children.biUnion Y
  touch : ∀ i ∈ U, ∃ p ∈ boxSet (Q i), ∀ K ∈ children, p ∉ interior K
  current : ∀ K ∈ children, Y K ⊆ X
  next : ∀ K ∈ children,
    ((Y K).card ≤ 1 ∧ Y K ⊆ inside R K) ∨
    ((∀ i ∈ Y K, boxSet (Q i) ⊆ K) ∧ sides K ≤ cap ∧
      (Y K ≠ X ∨ sides K < sides P))

/-- The empty list of runs permits lossless cuts and direct isolation.
The parameter B bounds the number of links before shortcuts. -/
def LocalCuts (h : ShellFamily R V F Q) (b : Fin n → Bool) (T : Family n)
    (B q W : ℕ) : Prop :=
  ∃ cap : ℕ, 8 ≤ cap ∧ cap ≤ W ∧
    ∀ (P : Region) (X : Family n), IsDisk P → P ⊆ F → sides P ≤ cap →
      X ⊆ V → (∀ i ∈ X, boxSet (Q i) ⊆ P) → fresh V Q P ⊆ X →
      2 ≤ X.card →
      ∃ (runs : Finset (Family n)) (U : Family n),
        (runs : Set (Family n)).PairwiseDisjoint id ∧ runs.biUnion id = U ∧
        runs.card ≤ 3*B ∧ U ⊆ fresh V Q P ∧
        (∀ A ∈ runs, ∃ s, Passage h b T A s) ∧
        ∀ D ⊆ U, D.card ≤ q →
          ∃ children Y, Partition R Q W cap P X U D children Y

end Lax610153.DiskCuts
end

-- Lax610153.CutConstant
section
noncomputable section

namespace Lax610153.CutConstant

open Lax610153.DiskCuts

open Lax610153.Definitions Lax610153.Ranking Lax610153.Regions

open Lax610153.Spines Lax610153.Shells Lax610153.SegmentTrees

open Lax610153.PreparedShells Lax610153.Dissection

open scoped Classical

def AtCoefficient (c : ℕ) : Prop :=
  ∀ {m : ℕ} {A : Fin m → Box ℕ} {S : Family m}
    {P : Region} {Z : Fin m → Box ℝ}, (∀ i, proper (A i)) → IsFrame A P →
    ∀ (h : ShellFamily A S P Z) (b : Fin m → Bool) (T : Family m), T ⊆ S →
      ∀ (k q : ℕ), 0 < k → isolates (fun i => central (Z i) (h.size i) (b i)) T P k →
        let B := c*k^4
        LocalCuts h b T B q (c*(B+q)^2)

end Lax610153.CutConstant
end
