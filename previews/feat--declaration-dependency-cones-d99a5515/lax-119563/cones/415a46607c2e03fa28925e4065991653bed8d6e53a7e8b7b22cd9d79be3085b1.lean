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
namespace Lax119563
end Lax119563

namespace Lax119563.ParitySystems
end Lax119563.ParitySystems

namespace Lax119563.ParitySystems.ParitySystem
end Lax119563.ParitySystems.ParitySystem

namespace Lax119563.ParitySystems.ParitySystem.known
end Lax119563.ParitySystems.ParitySystem.known
end

-- Lax119563.ImplicitParitySystems
section
namespace Lax119563.ImplicitParitySystems.BlockPerm
end Lax119563.ImplicitParitySystems.BlockPerm

namespace Lax119563.ImplicitParitySystems.Schema.binary
end Lax119563.ImplicitParitySystems.Schema.binary

namespace Lax119563.ImplicitParitySystems.Schema.domain
end Lax119563.ImplicitParitySystems.Schema.domain

namespace Lax119563.ImplicitParitySystems.Schema.equation
end Lax119563.ImplicitParitySystems.Schema.equation

namespace Lax119563.ImplicitParitySystems.Schema.ternary
end Lax119563.ImplicitParitySystems.Schema.ternary

open Lax119563.ParitySystems

namespace Lax119563.ImplicitParitySystems

/-- Block coordinates `𝔽₂^ℓ`. -/
abbrev BlockCoord (ℓ : ℕ) := Fin ℓ → ZMod 2

/-- Coordinates `ℭ = [k] × 𝔽₂^ℓ`. -/
abbrev Coord (k ℓ : ℕ) := Fin k × BlockCoord ℓ

variable {k ℓ w : ℕ}

/-- The support `{(i, a_i) : i ∈ [k]}` of the address with array `a`. -/
def supp (a : Fin k → BlockCoord ℓ) : Finset (Coord k ℓ) :=
  Finset.univ.image fun i => (i, a i)

namespace Schema

end Schema

namespace ImplicitParitySystem

end ImplicitParitySystem

end Lax119563.ImplicitParitySystems
end
