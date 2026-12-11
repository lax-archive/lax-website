-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.ENat.Lattice
import Mathlib.Data.Finset.Sort
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.List.FinRange
import Mathlib.Data.Nat.Bits
import Mathlib.Data.ZMod.Basic
import Mathlib.Data.ZMod.Defs
import Mathlib.Logic.Equiv.Fintype
import Mathlib.SetTheory.Cardinal.Finite

-- Lax119563.BinaryEncodings
section
namespace Lax119563.BinaryEncodings
end Lax119563.BinaryEncodings
end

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

namespace Schema

end Schema

namespace ImplicitParitySystem

end ImplicitParitySystem

end Lax119563.ImplicitParitySystems
end

-- Lax119563.ImplicitSystemEncodings
section
open Lax119563.ImplicitParitySystems Lax119563.BinaryEncodings

namespace Lax119563.ImplicitSystemEncodings

variable {k ℓ w : ℕ}

/-- The fixed-width description `b₀, …, b_{ℓ-1}` of a block coordinate. -/
def blockDescription (b : BlockCoord ℓ) : List ℕ :=
  (List.finRange ℓ).map fun t => (b t).val

end Lax119563.ImplicitSystemEncodings
end
