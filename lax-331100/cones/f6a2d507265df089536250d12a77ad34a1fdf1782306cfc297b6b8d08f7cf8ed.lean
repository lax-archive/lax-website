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

/-- A base is recorded as an ordered pair. Repetitions of that pair count once. -/
structure Family (S : Sample n) where
  pairs : Finset (Fin n × Fin n)
  bases : Finset (Fin n × Fin n)
  split : ∀ p ∈ pairs, (S.pt p.1).1 < 0 ∧ 0 < (S.pt p.2).1
  offAxis : ∀ i, (S.pt i).1 ≠ 0
  distinctX : Function.Injective (fun i => (S.pt i).1)
  witness : ∀ p ∈ pairs, ∃ v, (p.2,v) ∈ bases ∧ Contact S p.1 p.2 v

end Lax331100.Contacts
end
