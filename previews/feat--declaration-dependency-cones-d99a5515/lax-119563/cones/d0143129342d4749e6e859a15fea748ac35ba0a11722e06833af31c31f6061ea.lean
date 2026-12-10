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

-- Lax119563.ColoredGraphs
section
namespace Lax119563
end Lax119563

namespace Lax119563.ColoredGraphs
end Lax119563.ColoredGraphs

namespace Lax119563.ColoredGraphs.ColoredGraph
end Lax119563.ColoredGraphs.ColoredGraph
end

-- Lax119563.BinaryEncodings
section
namespace Lax119563.BinaryEncodings
end Lax119563.BinaryEncodings
end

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
namespace Lax119563.ImplicitParitySystems
end Lax119563.ImplicitParitySystems

namespace Lax119563.ImplicitParitySystems.BlockPerm
end Lax119563.ImplicitParitySystems.BlockPerm

namespace Lax119563.ImplicitParitySystems.ImplicitParitySystem
end Lax119563.ImplicitParitySystems.ImplicitParitySystem

namespace Lax119563.ImplicitParitySystems.Schema
end Lax119563.ImplicitParitySystems.Schema

namespace Lax119563.ImplicitParitySystems.Schema.binary
end Lax119563.ImplicitParitySystems.Schema.binary

namespace Lax119563.ImplicitParitySystems.Schema.domain
end Lax119563.ImplicitParitySystems.Schema.domain

namespace Lax119563.ImplicitParitySystems.Schema.equation
end Lax119563.ImplicitParitySystems.Schema.equation

namespace Lax119563.ImplicitParitySystems.Schema.ternary
end Lax119563.ImplicitParitySystems.Schema.ternary
end

-- Lax119563.ImplicitSystemEncodings
section
namespace Lax119563.ImplicitSystemEncodings.initNum
end Lax119563.ImplicitSystemEncodings.initNum

namespace Lax119563.ImplicitSystemEncodings.schemaDescription
end Lax119563.ImplicitSystemEncodings.schemaDescription

open Lax119563.ImplicitParitySystems Lax119563.BinaryEncodings

namespace Lax119563.ImplicitSystemEncodings

variable {k ℓ w : ℕ}

/-- The description `i, b₀, …, b_{ℓ-1}` of the coordinate with number `c = i · 2^ℓ + b`. -/
def coordNumDescription (ℓ c : ℕ) : List ℕ :=
  c / 2 ^ ℓ :: (List.range ℓ).map fun t => if c.testBit t then 1 else 0

end Lax119563.ImplicitSystemEncodings
end
