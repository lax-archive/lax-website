-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Order.Archimedean.Real.Basic
import Mathlib.Algebra.Order.Floor.Semiring
import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Maps
import Mathlib.Data.ENat.Lattice
import Mathlib.Data.Finset.Sort
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Int.Basic
import Mathlib.Data.List.FinRange
import Mathlib.Data.Matrix.Basic
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Nat.Log
import Mathlib.Data.ZMod.Basic
import Mathlib.Data.ZMod.Defs
import Mathlib.LinearAlgebra.Matrix.Rank
import Mathlib.Logic.Equiv.Fin.Basic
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

-- Lax228581.Treewidth
section
namespace Lax228581
end Lax228581

namespace Lax228581.Treewidth
end Lax228581.Treewidth

namespace Lax228581.Treewidth.TreeDecomposition
end Lax228581.Treewidth.TreeDecomposition
end

-- Lax119563.ColoredHomomorphisms
section
namespace Lax119563.ColoredHomomorphisms
end Lax119563.ColoredHomomorphisms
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

-- Lax119563.ContradictionTrees
section
namespace Lax119563.ContradictionTrees
end Lax119563.ContradictionTrees

namespace Lax119563.ContradictionTrees.HasDerivationWithin
end Lax119563.ContradictionTrees.HasDerivationWithin
end

-- Lax489179.Algorithms
section
namespace Lax489179
end Lax489179

namespace Lax489179.Algorithms
end Lax489179.Algorithms

namespace Lax489179.Algorithms.Mode
end Lax489179.Algorithms.Mode

namespace Lax489179.Algorithms.Mode.deterministic
end Lax489179.Algorithms.Mode.deterministic

namespace Lax489179.Algorithms.Mode.randomized
end Lax489179.Algorithms.Mode.randomized
end

-- Lax489179.TuringMachine
section
namespace Lax489179.TuringMachine.Config
end Lax489179.TuringMachine.Config

namespace Lax489179.TuringMachine.init
end Lax489179.TuringMachine.init

namespace Lax489179.TuringMachine.run
end Lax489179.TuringMachine.run

namespace Lax489179.TuringMachine.step
end Lax489179.TuringMachine.step

namespace Lax489179.TuringMachine.Move.offset
end Lax489179.TuringMachine.Move.offset

namespace Lax489179.TuringMachine

inductive Move
  | left
  | stay
  | right

inductive Instruction (tapes symbols states : ℕ)
  | halt (answer : Bool)
  | next (state : Fin states) (write : Fin tapes → Fin symbols)
      (move : Fin tapes → Move)

/-- The added constants ensure a nonempty control and tape set and
three distinct input/blank symbols. -/
structure Machine where
  tapes : ℕ
  symbols : ℕ
  states : ℕ
  transition : Fin (states + 1) → (Fin (tapes + 1) → Fin (symbols + 3)) →
    Bool → Instruction (tapes + 1) (symbols + 3) (states + 1)

def Deterministic (M : Machine) : Prop :=
  ∀ q scanned, M.transition q scanned false = M.transition q scanned true

end Lax489179.TuringMachine
end

-- Lax119563.DeterministicTime
section
namespace Lax119563
end Lax119563

namespace Lax119563.DeterministicTime
end Lax119563.DeterministicTime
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

-- Lax119563.BinaryEncodings
section
namespace Lax119563.BinaryEncodings
end Lax119563.BinaryEncodings
end

-- Lax119563.ImplicitSystemEncodings
section
namespace Lax119563.ImplicitSystemEncodings
end Lax119563.ImplicitSystemEncodings

namespace Lax119563.ImplicitSystemEncodings.initNum
end Lax119563.ImplicitSystemEncodings.initNum

namespace Lax119563.ImplicitSystemEncodings.schemaDescription
end Lax119563.ImplicitSystemEncodings.schemaDescription
end

-- Lax119563.PebbleGame
section
namespace Lax119563.PebbleGame
end Lax119563.PebbleGame

namespace Lax119563.PebbleGame.SurvivesFrom
end Lax119563.PebbleGame.SurvivesFrom
end

-- Lax119563.MatrixCompiler
section
open Lax119563.ColoredGraphs Lax119563.PebbleGame Lax119563.ImplicitParitySystems
  Lax119563.ImplicitSystemEncodings Lax119563.BinaryEncodings Lax119563.DeterministicTime

open Lax489179.TuringMachine (Machine Deterministic)

namespace Lax119563.MatrixCompiler

variable {k ℓ : ℕ}

/-- The check matrix `B`. Row `inl i` is the block-parity check comparing block `i` with the
last block; row `inr t` is the checksum check of bit `t` of the block coordinates. -/
def checkMatrix (k ℓ : ℕ) : Matrix (Fin (k - 1) ⊕ Fin ℓ) (Coord k ℓ) (ZMod 2) :=
  Matrix.of fun row c =>
    match row with
    | .inl i => if (c.1 : ℕ) = i ∨ (c.1 : ℕ) = k - 1 then 1 else 0
    | .inr t => c.2 t

end Lax119563.MatrixCompiler
end

-- Lax119563.RowSpaceCompiler
section
open Lax119563.ColoredGraphs Lax119563.PebbleGame Lax119563.ImplicitParitySystems
  Lax119563.MatrixCompiler Lax119563.ColoredHomomorphisms Lax119563.ContradictionTrees

namespace Lax119563.RowSpaceCompiler

variable {k ℓ : ℕ}

/-- The rank of `B_e`, the check matrix restricted to the coordinate domain of `e`. -/
noncomputable def rowRank {w : ℕ} (e : Schema k ℓ w) : ℕ :=
  (Matrix.of fun row (c : e.domain) => checkMatrix k ℓ row c).rank

/-- The size parameter `∑_v |ℭ_v| + (k+1) ∑_e (|ℭ_e| + 2^{rank B_e})` of the row-space
construction. -/
noncomputable def rowSpaceSize (I : ImplicitParitySystem k ℓ) : ℕ :=
  ∑ v, (I.domain v).card + (k + 1) * (I.schemas.map fun e => e.domain.card + 2 ^ rowRank e).sum

end Lax119563.RowSpaceCompiler
end
