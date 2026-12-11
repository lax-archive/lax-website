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

/-- Coordinates `ℭ = [k] × 𝔽₂^ℓ`. -/
abbrev Coord (k ℓ : ℕ) := Fin k × BlockCoord ℓ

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

/-- The number `∑_t b_t 2^t` of a block coordinate. -/
def blockNum (b : BlockCoord ℓ) : ℕ :=
  ∑ t : Fin ℓ, (b t).val * 2 ^ (t : ℕ)

/-- The number `i · 2^ℓ + b` of a coordinate `(i, b)`. -/
def coordNum (c : Coord k ℓ) : ℕ :=
  (c.1 : ℕ) * 2 ^ ℓ + blockNum c.2

/-- The description `i, b₀, …, b_{ℓ-1}` of the coordinate with number `c = i · 2^ℓ + b`. -/
def coordNumDescription (ℓ c : ℕ) : List ℕ :=
  c / 2 ^ ℓ :: (List.range ℓ).map fun t => if c.testBit t then 1 else 0

/-- The description `|D|, c₁, …, c_{|D|}` of a coordinate domain, with the coordinates in
increasing order of their numbers. -/
def domainDescription (D : Finset (Coord k ℓ)) : List ℕ :=
  let l := (D.image coordNum).sort (· ≤ ·)
  l.length :: l.flatMap (coordNumDescription ℓ)

end Lax119563.ImplicitSystemEncodings
end
