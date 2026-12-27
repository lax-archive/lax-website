-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Ring.Defs
import Mathlib.Order.BooleanAlgebra.Basic
import Mathlib.Order.Nat

-- Lax190964.LatticeSemirings
section
namespace Lax190964.LatticeSemirings

/-- The semiring `(L, ⊔, ⊓, ⊥, ⊤)` of a bounded distributive lattice `L`. -/
def LatticeSemiring (L : Type) : Type := L

namespace LatticeSemiring

variable {L : Type} [DistribLattice L] [BoundedOrder L]

end LatticeSemiring

/-- The Boolean semiring `𝔹 = ({0, 1}, ∨, ∧, 0, 1)`. -/
abbrev Boolean : Type := LatticeSemiring Bool

end Lax190964.LatticeSemirings
end
