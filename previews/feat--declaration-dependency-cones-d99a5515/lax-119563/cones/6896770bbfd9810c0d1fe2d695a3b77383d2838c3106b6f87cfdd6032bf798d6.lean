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
namespace Lax119563.ImplicitParitySystems.Schema.domain
end Lax119563.ImplicitParitySystems.Schema.domain

open Lax119563.ParitySystems

namespace Lax119563.ImplicitParitySystems

/-- Block coordinates `𝔽₂^ℓ`. -/
abbrev BlockCoord (ℓ : ℕ) := Fin ℓ → ZMod 2

/-- Coordinates `ℭ = [k] × 𝔽₂^ℓ`. -/
abbrev Coord (k ℓ : ℕ) := Fin k × BlockCoord ℓ

variable {k ℓ w : ℕ}

/-- A *block-induced* permutation `(i, b) ↦ (f(i), b + δ_i)` of `ℭ`, where `∑ δ_i = 0`. -/
structure BlockPerm (k ℓ : ℕ) where
  /-- The permutation `f` of the blocks. -/
  perm : Equiv.Perm (Fin k)
  /-- The shifts `δ_i`. -/
  shift : Fin k → BlockCoord ℓ
  sum_shift : ∑ i, shift i = 0

/-- The block-induced permutation acting on an address: `(π a)_{f(i)} = a_i + δ_i`. -/
def BlockPerm.act (π : BlockPerm k ℓ) (a : Fin k → BlockCoord ℓ) : Fin k → BlockCoord ℓ :=
  fun j => a (π.perm.symm j) + π.shift (π.perm.symm j)

/-- A binary or ternary *equation schema* over the locations `{0, …, w-1}`. -/
inductive Schema (k ℓ w : ℕ)
  /-- The binary schema `(u, v, ℭ_e, σ, τ)`. -/
  | binary (u v : Fin w) (domain : Finset (Coord k ℓ)) (σ τ : BlockPerm k ℓ)
  /-- The ternary schema `(u, v, w, ℭ_e, σ, τ, π)`. -/
  | ternary (u v w' : Fin w) (domain : Finset (Coord k ℓ)) (σ τ π : BlockPerm k ℓ)

namespace Schema

/-- The equation given by a schema for the address `a`, as its set of variables `X_{v, a'}`,
written as pairs `(v, a')`. -/
def equation : Schema k ℓ w → (Fin k → BlockCoord ℓ) → Finset (Fin w × (Fin k → BlockCoord ℓ))
  | binary u v _ σ τ, a => {(u, σ.act a), (v, τ.act a)}
  | ternary u v w' _ σ τ π, a => {(u, σ.act a), (v, τ.act a), (w', π.act a)}

end Schema

namespace ImplicitParitySystem

end ImplicitParitySystem

end Lax119563.ImplicitParitySystems
end
