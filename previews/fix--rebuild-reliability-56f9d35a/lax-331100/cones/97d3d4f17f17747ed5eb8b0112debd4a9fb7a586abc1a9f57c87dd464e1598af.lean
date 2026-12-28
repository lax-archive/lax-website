-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Finset.Prod
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Real.Basic
import Mathlib.Order.Interval.Finset.Nat

-- Lax331100.Geometry
section
namespace Lax331100.Geometry

open Finset

abbrev Point := ℝ × ℝ

def orient (p q r : Point) : ℝ :=
  (q.1 - p.1) * (r.2 - p.2) - (q.2 - p.2) * (r.1 - p.1)

def Inside (p q r z : Point) : Prop :=
  (0 < orient p q z ∧ 0 < orient q r z ∧ 0 < orient r p z) ∨
  (orient p q z < 0 ∧ orient q r z < 0 ∧ orient r p z < 0)

structure Sample (n : ℕ) where
  pt : Fin n → Point
  color : Fin n → Bool
  distinct : Function.Injective pt
  gp : ∀ i j k, i ≠ j → j ≠ k → k ≠ i → orient (pt i) (pt j) (pt k) ≠ 0

namespace Sample

variable {n : ℕ} (S : Sample n)

abbrev Triple (n : ℕ) := Fin n × Fin n × Fin n

def Good (t : Triple n) : Prop :=
  let (i,j,k) := t
  i < j ∧ j < k ∧ S.color i = S.color j ∧ S.color j = S.color k ∧
  ∀ l, ¬ Inside (S.pt i) (S.pt j) (S.pt k) (S.pt l)

noncomputable def triangles : Finset (Triple n) := by
  classical
  exact univ.filter S.Good

def edges (t : Triple n) : Finset (Fin n × Fin n) :=
  let (i,j,k) := t
  {(i,j), (i,k), (j,k)}

noncomputable def sides : Finset (Fin n × Fin n) := S.triangles.biUnion edges

end Sample

end Lax331100.Geometry
end

-- Lax331100.Hull
section
namespace Lax331100.Hull
end Lax331100.Hull
end

-- Lax331100.Counting
section
namespace Lax331100.Counting
end Lax331100.Counting
end

-- Lax331100.Contacts
section
namespace Lax331100.Contacts
end Lax331100.Contacts
end

-- Lax331100.Model
section
namespace Lax331100.Model

open Lax331100.Geometry Lax331100.Hull Lax331100.Contacts Finset

namespace Base

noncomputable def U (a : Point) := -a.1 / a.2

noncomputable def V (a : Point) := (a.1 - 1) / a.2

variable (A : Finset Point)

end Base

namespace Recovery

end Recovery

/-- Only the move and non-recrossing properties needed in the proof.
Ranks can be negated to treat a downward excursion. -/
structure Sweep (α : Type) (N : ℕ) where
  r : α → ℕ → ℤ
  down : ℕ → α
  step : ∀ x t, t < N → r x (t+1) ≤ r x t + 1 ∧ r x t ≤ r x (t+1) + 1
  uniqueDown : ∀ x t, t < N → r x (t+1) < r x t → down t = x
  passOver : ∀ x t, t < N → r x t < r x (t+1) →
    r (down t) t = r x t + 1 ∧
    ∀ s, t < s → s ≤ N → r (down t) s < r x s

namespace Sweep

variable {α : Type} {N : ℕ} (S : Sweep α N)

end Sweep

section

variable {n : ℕ}

/-- Decreasing lines and a common strictly increasing exit curve.
For each line, list the same-family swaps between the entrance and
exit curves. The rank just before the t-th swap is r i t. -/
structure Strip (n : ℕ) where
  slope : Fin n → ℝ
  intercept : Fin n → ℝ
  neg : ∀ i, slope i < 0
  curve : ℝ → ℝ
  mono : StrictMono curve
  stop : Fin n → ℝ
  meets : ∀ i, slope i * stop i + intercept i = curve (stop i)
  len : Fin n → ℕ
  z : Fin n → ℕ → ℝ
  order : ∀ i t s, t < s → s < len i → z i t < z i s
  before : ∀ i t, t < len i → z i t < stop i
  r : Fin n → ℕ → ℤ
  last : ∀ i, r i (len i) =
    ((univ.filter fun j => slope j * stop i + intercept j < curve (stop i)).card : ℤ)
  step : ∀ i t, t < len i → r i (t+1) ≤ r i t + 1 ∧ r i t ≤ r i (t+1) + 1
  other : Fin n → ℕ → Fin n
  equal : ∀ i t, t < len i → let j := other i t
    slope i * z i t + intercept i = slope j * z i t + intercept j
  rise : ∀ i t, t < len i → r i t < r i (t+1) →
    slope (other i t) < slope i ∧
    ∃ s, s < len (other i t) ∧ r (other i t) s = r i t + 1
  fall : ∀ i t, t < len i → r i (t+1) < r i t →
    slope i < slope (other i t)

namespace Strip

variable (D : Strip n)

end Strip

end

structure Selection (n : ℕ) where
  nodes : Finset ℕ
  k : ℕ → ℕ
  vertices : ℕ → Finset (Fin n)
  time : ℕ → Fin n → ℕ
  center : ℕ → Bool → ℤ
  rank : Fin n → Bool → ℕ → ℤ
  size : ∀ q ∈ nodes, k q ≤ 2*n
  earlier : ∀ q ∈ nodes, ∀ p ∈ nodes, q < p → k p ≤ k q
  step : ∀ u i t, rank u i (t+1) ≤ rank u i t + 2 ∧ rank u i t ≤ rank u i (t+1) + 2
  valid : ∀ q ∈ nodes, ∀ u ∈ vertices q, time q u < n
  inside : ∀ q ∈ nodes, ∀ u ∈ vertices q, ∀ i,
    center q i - 6 * (k q : ℤ) ≤ rank u i (time q u) ∧
    rank u i (time q u) ≤ center q i + 6 * (k q : ℤ)
  outside : ∀ q ∈ nodes, ∀ p ∈ nodes, q < p → ∀ u ∈ vertices q, u ∈ vertices p →
    ∃ i, rank u i (time p u) < center q i - 10 * (k q : ℤ) ∨
      center q i + 10 * (k q : ℤ) < rank u i (time p u)

namespace Selection

variable {n : ℕ} (S : Selection n)

end Selection

section

variable {n : ℕ}

end

abbrev Pair (n : ℕ) := Fin n × Fin n

variable {n A C G E : ℕ} {S : Sample n}

abbrev Code (n : ℕ) := ℕ × Sample.Triple n

open Base

end Lax331100.Model
end

-- Lax331100.Recovery
section
namespace Lax331100.Recovery

open Geometry

variable {n : ℕ} (S : Sample n)

def interior (i j k v : Fin n) : Prop :=
  Inside (S.pt i) (S.pt j) (S.pt k) (S.pt v)

structure Record (x y z d v : Fin n) : Prop where
  first : interior S d x z y
  second : interior S d x v y
  tip : interior S d y z v
  emptyLeft : ∀ i, ¬interior S d y v i
  emptyRight : ∀ i, ¬interior S y v z i

end Lax331100.Recovery
end

-- Lax331100.Observations
section
namespace Lax331100.Observations

open Geometry Model Model.Base Contacts

variable {n : ℕ} (S : Sample n)

noncomputable def localPt (y v d i : Fin n) : Point :=
  (orient (S.pt y) (S.pt i) (S.pt d) / orient (S.pt y) (S.pt v) (S.pt d),
   orient (S.pt y) (S.pt v) (S.pt i) / orient (S.pt y) (S.pt v) (S.pt d))

def Unused (i j : Fin n) := (i,j) ∉ S.sides ∧ (j,i) ∉ S.sides

def Between (a b t : ℝ) := min a b ≤ t ∧ t ≤ max a b

structure Repeated (d y v : Fin n) where
  other : Fin n
  diff : d ≠ other
  mixed : S.color y ≠ S.color v
  nd : orient (S.pt y) (S.pt v) (S.pt d) ≠ 0
  above : 0 < (localPt S y v d other).2
  empty1 : ∀ i, ¬ Lax331100.Recovery.interior S y v d i
  empty2 : ∀ i, ¬ Lax331100.Recovery.interior S y v other i
  clean : ∀ i, let t := localPt S y v d
               0 < (t i).2 →
               Between (U (t d)) (U (t other)) (U (t i)) →
               Between (V (t d)) (V (t other)) (V (t i)) →
               Unused S y i ∧ Unused S v i

end Lax331100.Observations
end

-- Lax331100.Reduction
section
namespace Lax331100.Reduction

open Geometry Model Counting Contacts Observations

variable {n : ℕ}

structure Records (S : Sample n) (B : Finset (Pair n)) where
  cells : Finset ℕ
  labels : ℕ → Finset (Fin n)
  codes : Pair n → Finset (Code n)
  fit : ∀ b ∈ B, ∀ c ∈ codes b, c.1 ∈ cells ∧ c.2.1 ∈ labels c.1 ∧
    c.2.2.1 ∈ labels c.1 ∧ c.2.2.2 ∈ labels c.1
  y : ∀ b ∈ B, ∀ c ∈ codes b, b.1 = c.2.2.1
  record : ∀ b ∈ B, ∀ c ∈ codes b, ∃ d,
    Lax331100.Recovery.Record S c.2.1 c.2.2.1 c.2.2.2 d b.2
  m : ℕ
  pos : 0 < m
  rich : ∀ b ∈ B, m ≤ (codes b).card

structure Batch (S : Sample n) (R H : ℕ) where
  pairs : Finset (Pair n)
  bases : Finset (Pair n)
  dense : n^2 ≤ R * pairs.card
  split : ∀ p ∈ pairs, (S.pt p.1).1 < 0 ∧ 0 < (S.pt p.2).1
  x_unique : Function.Injective (fun i => (S.pt i).1)
  off_axis : ∀ i, (S.pt i).1 ≠ 0
  data : Records S bases
  budget : H * (∑ q ∈ data.cells, (data.labels q).card ^ 3) ≤ n^2 * data.m
  repeated : ∀ p ∈ pairs, ∃ v, (p.2,v) ∈ bases ∧ Nonempty (Repeated S p.1 p.2 v)

end Lax331100.Reduction
end

-- Lax331100.Lists
section
namespace Lax331100.Lists

open Finset Geometry Model Contacts Counting Observations Reduction

variable {n : ℕ}

/-- The two sides of each base can be distinguished by doubling the
number of cell tags. The constants C and W are allowed to absorb this. -/
structure GridLists (S : Sample n) (R H : ℕ) where
  inc : Finset (Pair n)
  dense : n^2 ≤ R * inc.card
  split : ∀ i ∈ inc, (S.pt i.1).1 < 0 ∧ 0 < (S.pt i.2).1
  x_unique : Function.Injective (fun i => (S.pt i).1)
  off_axis : ∀ i, (S.pt i).1 ≠ 0
  tags : Finset ℕ
  tag : Pair n → ℕ
  labels : ℕ → Finset (Fin n)
  tip : Pair n → Fin n
  first : Pair n → Finset (Fin n)
  last : Pair n → Finset (Fin n)
  L : ℕ
  C : ℕ
  W : ℕ
  pos : 0 < L
  large : H * C * W^3 ≤ L
  count : tags.card * L^2 ≤ C * n^2
  width : ∀ q ∈ tags, (labels q).card ≤ W * L
  fit : ∀ i ∈ inc, tag i ∈ tags ∧ first i ⊆ labels (tag i) ∧
    i.2 ∈ labels (tag i) ∧ last i ⊆ labels (tag i)
  rich : ∀ i ∈ inc, L ≤ (first i).card ∧ L ≤ (last i).card
  records : ∀ i ∈ inc, ∀ x ∈ first i, ∀ z ∈ last i,
    Lax331100.Recovery.Record S x i.2 z i.1 (tip i)
  mixed : ∀ i ∈ inc, S.color i.2 ≠ S.color (tip i)
  sameSide : ∀ i ∈ inc, ∀ j ∈ inc, tag i = tag j → i.2 = j.2 → tip i = tip j →
    0 < (localPt S i.2 (tip i) i.1 j.1).2
  clean : ∀ i ∈ inc, ∀ j ∈ inc, tag i = tag j → i.2 = j.2 → tip i = tip j →
    ∀ a, let t := localPt S i.2 (tip i) i.1
         0 < (t a).2 →
         Between (Base.U (t i.1)) (Base.U (t j.1)) (Base.U (t a)) →
         Between (Base.V (t i.1)) (Base.V (t j.1)) (Base.V (t a)) →
         Unused S i.2 a ∧ Unused S (tip i) a

axiom retain {R H : ℕ} {S : Sample n} (h : GridLists S R H)
    (size : 2*R ≤ H) : Nonempty (Batch S (2*R) H)

end Lax331100.Lists
end
