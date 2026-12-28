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

structure Sample (n : ℕ) where
  pt : Fin n → Point
  color : Fin n → Bool
  distinct : Function.Injective pt
  gp : ∀ i j k, i ≠ j → j ≠ k → k ≠ i → orient (pt i) (pt j) (pt k) ≠ 0

namespace Sample

variable {n : ℕ} (S : Sample n)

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

end Lax331100.Model
end

-- Lax331100.Costs
section
namespace Lax331100.Costs

open Finset Geometry Hull Contacts Model Model.Base Model.Recovery

axiom impossible {n A C G E : ℕ} {S : Sample n} (D : Ledger S A C G E) (hn : 0 < n)
    (hc : A * (9*A + 4) < C) (hg : C * (E+1) ≤ G) : False

end Lax331100.Costs
end
