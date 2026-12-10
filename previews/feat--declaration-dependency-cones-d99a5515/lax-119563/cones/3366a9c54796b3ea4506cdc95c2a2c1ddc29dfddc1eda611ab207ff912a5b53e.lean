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

variable {k ℓ w : ℕ}

/-- A *block-induced* permutation `(i, b) ↦ (f(i), b + δ_i)` of `ℭ`, where `∑ δ_i = 0`. -/
structure BlockPerm (k ℓ : ℕ) where
  /-- The permutation `f` of the blocks. -/
  perm : Equiv.Perm (Fin k)
  /-- The shifts `δ_i`. -/
  shift : Fin k → BlockCoord ℓ
  sum_shift : ∑ i, shift i = 0

namespace Schema

end Schema

namespace ImplicitParitySystem

end ImplicitParitySystem

end Lax119563.ImplicitParitySystems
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

/-- The fixed-width description `b₀, …, b_{ℓ-1}` of a block coordinate. -/
def blockDescription (b : BlockCoord ℓ) : List ℕ :=
  (List.finRange ℓ).map fun t => (b t).val

/-- The description `f(0), …, f(k-1), δ₀, …, δ_{k-1}` of a block-induced permutation, with the
shifts written with fixed width. -/
def permDescription (π : BlockPerm k ℓ) : List ℕ :=
  (List.finRange k).map (fun i => (π.perm i : ℕ)) ++
    (List.finRange k).flatMap (fun i => blockDescription (π.shift i))

end Lax119563.ImplicitSystemEncodings
end
