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
open Lax119563.ColoredGraphs

namespace Lax119563.BinaryEncodings

/-- The self-delimiting binary code of a natural number: its binary digits `d`, least
significant first, each written as `true, d`, followed by `false`. -/
def encodeNat (m : ℕ) : List Bool :=
  (Nat.bits m).flatMap (fun d => [true, d]) ++ [false]

/-- The code of a list of natural numbers: the concatenation of the codes of its entries. -/
def encodeNats (l : List ℕ) : List Bool :=
  l.flatMap encodeNat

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
namespace Lax119563.ImplicitParitySystems.Schema.equation
end Lax119563.ImplicitParitySystems.Schema.equation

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

/-- The block-induced permutation acting on a coordinate. -/
def BlockPerm.apply (π : BlockPerm k ℓ) (c : Coord k ℓ) : Coord k ℓ :=
  (π.perm c.1, c.2 + π.shift c.1)

/-- A binary or ternary *equation schema* over the locations `{0, …, w-1}`. -/
inductive Schema (k ℓ w : ℕ)
  /-- The binary schema `(u, v, ℭ_e, σ, τ)`. -/
  | binary (u v : Fin w) (domain : Finset (Coord k ℓ)) (σ τ : BlockPerm k ℓ)
  /-- The ternary schema `(u, v, w, ℭ_e, σ, τ, π)`. -/
  | ternary (u v w' : Fin w) (domain : Finset (Coord k ℓ)) (σ τ π : BlockPerm k ℓ)

namespace Schema

/-- The coordinate domain `ℭ_e` of a schema. -/
def domain : Schema k ℓ w → Finset (Coord k ℓ)
  | binary _ _ D _ _ => D
  | ternary _ _ _ D _ _ _ => D

/-- The set of locations of a schema. -/
def locations : Schema k ℓ w → Finset (Fin w)
  | binary u v _ _ _ => {u, v}
  | ternary u v w' _ _ _ _ => {u, v, w'}

/-- The locations of a schema are distinct, and its permutations map its coordinate domain
into the coordinate domains of the respective locations. -/
def WellFormed (dom : Fin w → Finset (Coord k ℓ)) : Schema k ℓ w → Prop
  | binary u v D σ τ => u ≠ v ∧ D.image σ.apply ⊆ dom u ∧ D.image τ.apply ⊆ dom v
  | ternary u v w' D σ τ π => u ≠ v ∧ u ≠ w' ∧ v ≠ w' ∧
      D.image σ.apply ⊆ dom u ∧ D.image τ.apply ⊆ dom v ∧ D.image π.apply ⊆ dom w'

end Schema

/-- An *implicit parity system* with coordinates `[k] × 𝔽₂^ℓ`. -/
structure ImplicitParitySystem (k ℓ : ℕ) where
  /-- The number of locations; the locations are `0, …, numLocations - 1`. -/
  numLocations : ℕ
  /-- The coordinate domain `ℭ_v` of each location. -/
  domain : Fin numLocations → Finset (Coord k ℓ)
  /-- The equation schemas. -/
  schemas : List (Schema k ℓ numLocations)
  /-- The initialization `ι`; `none` stands for `⋆`. -/
  init : Fin numLocations → Option (ZMod 2)
  schema_wellFormed : ∀ e ∈ schemas, e.WellFormed domain
  /-- The sets of locations of distinct schemas intersect in at most one location. -/
  schemas_meet : schemas.Pairwise fun e e' => (e.locations ∩ e'.locations).card ≤ 1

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

/-- The fixed-width description `b₀, …, b_{ℓ-1}` of a block coordinate. -/
def blockDescription (b : BlockCoord ℓ) : List ℕ :=
  (List.finRange ℓ).map fun t => (b t).val

/-- The description `i, b₀, …, b_{ℓ-1}` of the coordinate with number `c = i · 2^ℓ + b`. -/
def coordNumDescription (ℓ c : ℕ) : List ℕ :=
  c / 2 ^ ℓ :: (List.range ℓ).map fun t => if c.testBit t then 1 else 0

/-- The description `|D|, c₁, …, c_{|D|}` of a coordinate domain, with the coordinates in
increasing order of their numbers. -/
def domainDescription (D : Finset (Coord k ℓ)) : List ℕ :=
  let l := (D.image coordNum).sort (· ≤ ·)
  l.length :: l.flatMap (coordNumDescription ℓ)

/-- The description `f(0), …, f(k-1), δ₀, …, δ_{k-1}` of a block-induced permutation, with the
shifts written with fixed width. -/
def permDescription (π : BlockPerm k ℓ) : List ℕ :=
  (List.finRange k).map (fun i => (π.perm i : ℕ)) ++
    (List.finRange k).flatMap (fun i => blockDescription (π.shift i))

/-- The description of an equation schema. -/
def schemaDescription : Schema k ℓ w → List ℕ
  | .binary u v D σ τ =>
      [2, (u : ℕ), (v : ℕ)] ++ domainDescription D ++ permDescription σ ++ permDescription τ
  | .ternary u v w' D σ τ π =>
      [3, (u : ℕ), (v : ℕ), (w' : ℕ)] ++ domainDescription D ++ permDescription σ ++
        permDescription τ ++ permDescription π

/-- The number of an initialization value: `⋆ ↦ 0`, `0 ↦ 1`, `1 ↦ 2`. -/
def initNum : Option (ZMod 2) → ℕ
  | none => 0
  | some b => b.val + 1

/-- The description of an implicit parity system as a list of natural numbers. -/
def systemDescription (I : ImplicitParitySystem k ℓ) : List ℕ :=
  [k, ℓ, I.numLocations] ++
    (List.finRange I.numLocations).flatMap
      (fun v => initNum (I.init v) :: domainDescription (I.domain v)) ++
    I.schemas.length :: I.schemas.flatMap schemaDescription

/-- The binary encoding of an implicit parity system. -/
def encodeSystem (I : ImplicitParitySystem k ℓ) : List Bool :=
  encodeNats (systemDescription I)

/-- The bit length `H` of an implicit parity system. -/
def bitLength (I : ImplicitParitySystem k ℓ) : ℕ :=
  (encodeSystem I).length

end Lax119563.ImplicitSystemEncodings
end
