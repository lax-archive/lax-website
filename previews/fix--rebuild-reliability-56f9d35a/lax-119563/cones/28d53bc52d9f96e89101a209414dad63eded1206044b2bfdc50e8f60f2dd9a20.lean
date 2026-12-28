-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.ENat.Lattice
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.ZMod.Basic
import Mathlib.Data.ZMod.Defs
import Mathlib.Logic.Equiv.Fintype

-- Lax119563.ParitySystems
section
namespace Lax119563.ParitySystems
end Lax119563.ParitySystems
end

-- Lax119563.ImplicitParitySystems
section
open Lax119563.ParitySystems

namespace Lax119563.ImplicitParitySystems

/-- Block coordinates `𝔽₂^ℓ`. -/
abbrev BlockCoord (ℓ : ℕ) := Fin ℓ → ZMod 2

variable {k ℓ w : ℕ}

/-- An array `(a_1, …, a_k)` of block coordinates is an *address* if its entries sum to zero. -/
def IsAddress (a : Fin k → BlockCoord ℓ) : Prop :=
  ∑ i, a i = 0

namespace Schema

end Schema

namespace ImplicitParitySystem

end ImplicitParitySystem

end Lax119563.ImplicitParitySystems
end
