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

end Sample

end Lax331100.Geometry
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

axiom unique {x y z d e v w : Fin n}
    (a : Record S x y z d v) (b : Record S x y z e w) : v = w

end Lax331100.Recovery
end
