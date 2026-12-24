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
import Mathlib.Topology.Instances.Real.Lemmas
import Mathlib.Topology.Order.DenselyOrdered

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

def closed (B : Box ℕ) : Region :=
  Set.Icc (B.x.lo : ℝ) B.x.hi ×ˢ Set.Icc (B.y.lo : ℝ) B.y.hi

variable {n : ℕ}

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

inductive Isolates : Region → Family n → Prop
  | leaf (P : Region) (S : Family n) (disk : IsDisk P) (budget : sides P ≤ W)
      (small : S.card ≤ 1) (within : S ⊆ inside B P) : Isolates P S
  | split (P : Region) (children : Finset Region) (T : Region → Family n)
      (disk : IsDisk P) (nonempty : children.Nonempty)
      (sub : ∀ Q ∈ children, Q ⊆ P)
      (cover : ∀ p ∈ P, ∃ Q ∈ children, p ∈ Q)
      (apart : (children : Set Region).PairwiseDisjoint interior)
      (budget : sides P + (∑ Q ∈ children, sides Q) ≤ W)
      (next : ∀ Q ∈ children, Isolates Q (T Q)) :
      Isolates P (children.biUnion T)

/-- The comparison property for one ranked instance. -/
def Structural (F : Region) (w : Fin n → ℚ) (ε : ℚ) : Prop :=
  ∀ S : Family n, (graph B).IsIndepSet S →
    ∃ T ⊆ S, (1 - ε) * weight w S ≤ weight w T ∧ Isolates B W F T

/-- The uniform geometric obligation at fixed accuracy and boundary budget. -/
def DissectionBound (ε : ℚ) (bound : ℕ) : Prop :=
  ∀ {m : ℕ} (a : Bool) (R : Fin m → Box ℚ), (∀ i, proper (R i)) →
    ∀ w : Fin m → ℚ, (∀ i, 0 ≤ w i) →
    ∀ F, IsFrame (rankBox a R) F → Structural (rankBox a R) bound F w ε

/-- Section 3's explicit choice, for accuracy 1/k and ρ = 1/(64k). -/
def width (k : ℕ) : ℕ :=
  let m := 16 * (64 * k)
  let s := 40 * (64 * k)
  let K := (20 * s^3)^m
  let C := (m * s * K)^128
  let a := 8 * C^2 * (64 * k)
  2^(130 * a)

/-- The uniform geometric statement proved by dissection_theorem. -/
def DissectionTheorem : Prop :=
  ∃ k₀ : ℕ, 0 < k₀ ∧ ∀ k ≥ k₀, DissectionBound (1 / (k : ℚ)) (width k)

end Lax610153.Dissection
end
