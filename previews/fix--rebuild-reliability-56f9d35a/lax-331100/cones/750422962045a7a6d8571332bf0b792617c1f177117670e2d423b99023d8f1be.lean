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

def ClosedUnderTriangles (U : Finset (Fin n)) : Prop :=
  ∀ {i j k l}, i ∈ U → j ∈ U → k ∈ U →
    Inside (S.pt i) (S.pt j) (S.pt k) (S.pt l) → l ∈ U

def part (U : Finset (Fin n)) (b : Bool) := U.filter fun i => S.color i = b

end Sample

end Lax331100.Geometry
end

-- Lax331100.Hull
section
namespace Lax331100.Hull

open Geometry

structure Form where
  a : ℝ
  b : ℝ
  c : ℝ
  regular : a ≠ 0 ∨ b ≠ 0

noncomputable def Form.atPt (L : Form) (p : Point) := L.a * p.1 + L.b * p.2 + L.c

def Supported {n : ℕ} (S : Sample n) (T : Finset (Fin n)) : Prop :=
  ∀ v ∈ T, ∃ F : Form, F.atPt (S.pt v) = 0 ∧ ∀ w ∈ T, F.atPt (S.pt w) ≤ 0

end Lax331100.Hull
end

-- Lax331100.Marks
section
namespace Lax331100.Marks

open Finset Geometry

variable {n : ℕ} (S : Sample n) (U : Finset (Fin n))

def Slot (p x z r : Fin n) : Prop :=
  x ∈ S.part U (S.color p) ∧ r ∈ S.part U (S.color p) ∧ z ∈ S.part U (!S.color p) ∧
  0 < orient (S.pt p) (S.pt x) (S.pt r) ∧
  Inside (S.pt p) (S.pt x) (S.pt r) (S.pt z) ∧
  ∀ w ∈ U, 0 < orient (S.pt p) (S.pt x) (S.pt w) →
    0 < orient (S.pt p) (S.pt w) (S.pt r) → w = z

def Regular (p q : Fin n) : Prop :=
  (∃ x r, Slot S U p x q r) ∨
    ((∃ z r, Slot S U p q z r) ∧ (∃ x z, Slot S U p x z q))

noncomputable def exceptions (p : Fin n) := by
  classical
  exact U.filter (fun q => ¬Regular S U p q)

end Lax331100.Marks
end

-- Lax331100.Counting
section
namespace Lax331100.Counting

open Geometry Hull

def JointBound : Prop :=
  ∃ c : ℝ, 0 < c ∧ ∃ N : ℕ, ∀ n ≥ N, ∀ S : Sample n,
    c * (n : ℝ)^2 ≤ S.sides.card ∧ (c / 3) * (n : ℝ)^2 ≤ S.triangles.card

end Lax331100.Counting
end

-- Lax331100.Contacts
section
namespace Lax331100.Contacts

open Finset Geometry Hull Marks Counting

variable {n : ℕ}

def side (S : Sample n) (i j k : Fin n) (s : ℝ) :=
  0 < s * orient (S.pt i) (S.pt j) (S.pt k)

def Contact (S : Sample n) (d y v : Fin n) : Prop :=
  ∃ (f : Fin n) (s t : ℝ), side S y v d s ∧ side S y v f s ∧
    side S d f y t ∧ side S d f v t ∧
    ∀ i, side S y v i s → ¬ side S d f i t

/-- Reorientation, color interchange or perturbation may be used if
the color classes and strict triangle memberships are preserved. -/
def SameData (S Q : Sample n) : Prop :=
  (∀ i j, S.color i = S.color j ↔ Q.color i = Q.color j) ∧
  (∀ i j k l, Inside (S.pt i) (S.pt j) (S.pt k) (S.pt l) ↔
    Inside (Q.pt i) (Q.pt j) (Q.pt k) (Q.pt l))

def FewExceptions (S : Sample n) (K : ℕ) : Prop :=
  ∀ U, S.ClosedUnderTriangles U → K * (∑ p ∈ U, (exceptions S U p).card) ≤ n^2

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

/-- The nonexceptional partners of one selected vertex u. -/
structure Mutual (S : Sample n) (u : Fin n) (T : Finset (Fin n)) where
  x : Fin n
  y : Fin n
  gp : orient (S.pt u) (S.pt x) (S.pt y) ≠ 0
  cut : ∀ v ∈ T, orient (S.pt u) (S.pt v) (S.pt x) *
    orient (S.pt u) (S.pt v) (S.pt y) < 0
  F : Fin n → Form
  H : Fin n → Form
  through : ∀ v ∈ T, (F v).atPt (S.pt u) = 0 ∧ (H v).atPt (S.pt v) = 0
  partner : ∀ v ∈ T, 0 < (F v).atPt (S.pt v)
  neighbors : ∀ v ∈ T, 0 < (H v).atPt (S.pt x) ∧ 0 < (H v).atPt (S.pt y)
  empty : ∀ v ∈ T, ∀ z, ¬ (0 < (F v).atPt (S.pt z) ∧ 0 < (H v).atPt (S.pt z))

end

abbrev Pair (n : ℕ) := Fin n × Fin n

variable {n A C G E : ℕ} {S : Sample n}

/-- The inverse density and all local constants can
be enlarged to a single integer A. The distinguished-event threshold
is 1/(C G). The fields are hypotheses, not postulates. -/
structure Ledger (S : Sample n) (A C G E : ℕ) where
  sel : Selection n
  g : ℕ → ℕ
  scale : ∀ q ∈ sel.nodes, C * G ≤ sel.k q
  groups : ∀ q ∈ sel.nodes, g q * sel.k q ≤ G * (sel.vertices q).card
  exceptional : ℕ → Finset (Pair n)
  boundary : ℕ → Finset (Pair n)
  fewEx : ∀ q ∈ sel.nodes, (exceptional q).card ≤ A * (sel.k q * g q)
  fewBd : ∀ q ∈ sel.nodes, C * G * (boundary q).card ≤ A * (sel.k q ^ 2 * g q)
  normal : ℕ → Fin n → Finset (Fin n)
  pool : ℕ → Fin n → Finset (Fin n)
  sub : ∀ q ∈ sel.nodes, ∀ u ∈ sel.vertices q, normal q u ⊆ pool q u
  witness : ∀ q ∈ sel.nodes, ∀ u ∈ sel.vertices q, Mutual S u (normal q u)
  inherited : ∀ q ∈ sel.nodes, ∀ u ∈ sel.vertices q, ∀ T ⊆ pool q u,
    Supported S T → G * T.card ≤ A * sel.k q
  leaves : Finset ℕ
  fewLeaves : G^2 * leaves.card ≤ 4 * n^2
  left : ℕ → Finset (Fin n)
  right : ℕ → Finset (Fin n)
  small : ∀ q ∈ leaves, (left q).card ≤ E ∧ (right q).card ≤ E
  canon : Pair n → Pair n
  meetings : Finset (Pair n)
  density : n^2 ≤ A * meetings.card
  cover : meetings ⊆ (sel.nodes.biUnion (fun q =>
      (exceptional q ∪ boundary q ∪
        ((sel.vertices q).biUnion fun u => {u} ×ˢ normal q u)).image canon)) ∪
      (leaves.biUnion fun q => left q ×ˢ right q)

open Base

/-- The sparse boundary count here is only for the mixed bases. -/
structure Network (S : Sample n) (R H : ℕ) where
  pairs : Finset (Pair n)
  bases : Finset (Pair n)
  dense : n^2 ≤ R * pairs.card
  split : ∀ p ∈ pairs, (S.pt p.1).1 < 0 ∧ 0 < (S.pt p.2).1
  x_unique : Function.Injective (fun i => (S.pt i).1)
  off_axis : ∀ i, (S.pt i).1 ≠ 0
  smallHull : ∀ T, Supported S T → H * T.card ≤ n

/-- Unverified input II. A finite, uniform version of the geometric
processing argument. C precedes E and G, and H is chosen last. -/
def Processing : Prop :=
  ∀ R : ℕ, 0 < R → ∃ A : ℕ, 0 < A ∧ ∀ C : ℕ, 4 ≤ C →
    ∃ E : ℕ, ∀ G : ℕ, C ≤ G → ∃ H N : ℕ, 0 < H ∧
    ∀ n ≥ N, ∀ S : Sample n, ∀ D : Network S R H, H * D.bases.card ≤ n^2 →
      (∀ p ∈ D.pairs, ∃ v, (p.2,v) ∈ D.bases ∧ Contact S p.1 p.2 v) →
      Nonempty (Ledger S A C G E)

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

end Lax331100.Observations
end

-- Lax331100.Reduction
section
namespace Lax331100.Reduction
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

/-- Production of the lists and their geometric tests is still open. -/
def FindLists : Prop :=
  ∃ R : ℕ, 0 < R ∧ ∀ H : ℕ, 0 < H → ∃ K N : ℕ, 0 < K ∧
    ∀ n ≥ N, ∀ S : Sample n, K * S.sides.card < n^2 → FewExceptions S K →
      ∃ Q : Sample n, SameData S Q ∧ Nonempty (GridLists Q R H)

axiom main_conditional (lists : FindLists) (process : Processing) : JointBound

end Lax331100.Lists
end
