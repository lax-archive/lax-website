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
end Lax331100.Model

namespace Lax331100.Model.Base
end Lax331100.Model.Base

namespace Lax331100.Model.Recovery
end Lax331100.Model.Recovery
end

-- Lax331100.Support
section
namespace Lax331100.Support

open Finset Geometry Hull Contacts Model Model.Base Model.Recovery

axiom inside_iff  {a b c z : Point} (nd : orient a b c ≠ 0) :
    Inside a b c z ↔ ∃ r s t : ℝ, 0 < r ∧ 0 < s ∧ 0 < t ∧
      r+s+t=1 ∧ z.1=r*a.1+s*b.1+t*c.1 ∧ z.2=r*a.2+s*b.2+t*c.2

end Lax331100.Support
end
