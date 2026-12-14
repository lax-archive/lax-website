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

end Sample

end Lax331100.Geometry
end

-- Lax331100.Hull
section
namespace Lax331100.Hull
end Lax331100.Hull
end

-- Lax331100.Marks
section
namespace Lax331100.Marks
end Lax331100.Marks
end

-- Lax331100.Counting
section
namespace Lax331100.Counting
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

end Lax331100.Contacts
end

-- Lax331100.Direct
section
namespace Lax331100.Direct

open Finset Geometry Contacts

/-- Proposition 5.1 for any balanced vertical cut with distinct x-coordinates.
The finite threshold K makes the assumption B = o(n²) quantitative. -/
def TwoWayContacts : Prop :=
  ∀ L : ℕ, 0 < L → ∃ K : ℕ, 0 < K ∧ ∀ n ≥ K, ∀ S : Sample n,
    K * S.sides.card < n^2 → Function.Injective (fun i => (S.pt i).1) →
    ∀ A C : Finset (Fin n),
      (∀ i ∈ A, ∀ j ∈ C, (S.pt i).1 < (S.pt j).1) →
      (∀ i, i ∈ A ∨ i ∈ C) → n ≤ 3*A.card → n ≤ 3*C.card →
      ∃ E M : Finset (Fin n × Fin n), E ⊆ A ×ˢ C ∧
        n^2 ≤ 32*E.card ∧ L*M.card ≤ n^2 ∧
        (∀ p ∈ E, ∃ w, (p.2,w) ∈ M ∧ Contact S p.1 p.2 w) ∧
        (∀ p ∈ E, ∃ w, (p.1,w) ∈ M ∧ Contact S p.2 p.1 w)

axiom two_way_contacts : TwoWayContacts

end Lax331100.Direct
end
