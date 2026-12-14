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

end Sample

end Lax331100.Geometry
end

-- Lax331100.Hull
section
namespace Lax331100.Hull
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

def Y : Point := (0,0)

def X : Point := (1,0)

def Z : Point := (0,1)

structure Record (A : Finset Point) (d v : Point) : Prop where
  mem : v ∈ A
  outer : Inside d X Z Y
  second : Inside d X v Y
  third : Inside d Y Z v
  empty1 : ∀ w ∈ A, ¬Inside d Y v w
  empty2 : ∀ w ∈ A, ¬Inside Y v Z w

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

/-- All records for a fixed triple use one common normalized chart.
The first coordinate of each code is the cell, kept to simplify counting. -/
structure Coding (B : Finset (Pair n)) where
  cells : Finset ℕ
  labels : ℕ → Finset (Fin n)
  codes : Pair n → Finset (Code n)
  fit : ∀ b ∈ B, ∀ c ∈ codes b, c.1 ∈ cells ∧ c.2.1 ∈ labels c.1 ∧
    c.2.2.1 ∈ labels c.1 ∧ c.2.2.2 ∈ labels c.1
  chart : Code n → Fin n → Point
  one : ∀ c, Function.Injective (chart c)
  y : ∀ b ∈ B, ∀ c ∈ codes b, b.1 = c.2.2.1
  record : ∀ b ∈ B, ∀ c ∈ codes b, ∃ d,
    Recovery.Record (univ.image (chart c)) d (chart c b.2)
  gp : ∀ b ∈ B, ∀ b' ∈ B, ∀ c ∈ codes b, c ∈ codes b' → b.2 ≠ b'.2 →
    orient Recovery.Y (chart c b.2) (chart c b'.2) ≠ 0 ∧
    orient Recovery.Z (chart c b.2) (chart c b'.2) ≠ 0
  m : ℕ
  pos : 0 < m
  rich : ∀ b ∈ B, m ≤ (codes b).card

open Base

end Lax331100.Model
end

-- Lax331100.AuditReduction
section
namespace Lax331100.AuditReduction

open Finset Geometry Hull Contacts Model Model.Base Model.Recovery

axiom sparse {n : ℕ} {B : Finset (Pair n)} (D : Coding B) (H : ℕ)
    (budget : H * (∑ q ∈ D.cells, (D.labels q).card ^ 3) ≤ n^2 * D.m) :
    H * B.card ≤ n^2

end Lax331100.AuditReduction
end
