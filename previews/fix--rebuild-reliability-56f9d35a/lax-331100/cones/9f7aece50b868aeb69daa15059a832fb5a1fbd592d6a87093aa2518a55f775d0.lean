-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Finset.Prod
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Real.Basic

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

axiom angular_exceptions (hU : S.ClosedUnderTriangles U) :
    ∑ p ∈ U, (exceptions S U p).card ≤ 12 * (S.sides.card + U.card)

end Lax331100.Marks
end
