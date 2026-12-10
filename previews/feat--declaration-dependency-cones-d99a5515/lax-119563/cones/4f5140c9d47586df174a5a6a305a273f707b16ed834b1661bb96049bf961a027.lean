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
namespace Lax119563.ColoredGraphs

/-- A *colored graph* on the vertex set `{0, …, n-1}`, with colors in `ℕ`. -/
structure ColoredGraph where
  /-- The number of vertices. -/
  n : ℕ
  /-- The underlying simple graph; `graph.Adj p q` means that `pq` is an edge. -/
  graph : SimpleGraph (Fin n)
  /-- The vertex coloring. -/
  color : Fin n → ℕ

end Lax119563.ColoredGraphs
end

-- Lax228581.Treewidth
section
namespace Lax228581.Treewidth

/-- A tree decomposition of a simple graph: a finite tree of nodes with a bag
of graph vertices at each node, such that the bags cover every vertex and
every edge, and the nodes whose bags contain any fixed vertex induce a
connected subgraph of the tree. -/
structure TreeDecomposition {V : Type} (G : SimpleGraph V) where
  /-- The node type of the decomposition tree. -/
  Node : Type
  /-- The decomposition tree is finite. -/
  [nodeFintype : Fintype Node]
  /-- The graph on the decomposition nodes. -/
  tree : SimpleGraph Node
  /-- The node graph is a tree. -/
  isTree : tree.IsTree
  /-- The bag assigned to each decomposition node. -/
  bag : Node → Finset V
  /-- Every graph vertex appears in at least one bag. -/
  vertex_mem_bag : ∀ v : V, ∃ i : Node, v ∈ bag i
  /-- Every graph edge has both endpoints together in at least one bag. -/
  edge_mem_bag : ∀ ⦃u v : V⦄, G.Adj u v → ∃ i : Node, u ∈ bag i ∧ v ∈ bag i
  /-- For each graph vertex, the nodes whose bags contain it induce a
  connected subgraph of the tree. -/
  bag_indices_connected :
    ∀ v : V, (tree.induce {i : Node | v ∈ bag i}).Connected

/-- `G` has a tree decomposition all of whose bags have at most `w + 1`
vertices. -/
def HasTreewidthAtMost {V : Type} (G : SimpleGraph V) (w : ℕ) : Prop :=
  ∃ D : TreeDecomposition G, ∀ i, (D.bag i).card ≤ w + 1

end Lax228581.Treewidth
end

-- Lax119563.ColoredHomomorphisms
section
open Lax119563.ColoredGraphs Lax228581.Treewidth

namespace Lax119563.ColoredHomomorphisms

/-- $\hom(F, G)$: the number of color-preserving homomorphisms from `F` to `G`. -/
noncomputable def hom (F G : ColoredGraph) : ℕ :=
  Nat.card {h : F.graph →g G.graph // ∀ v, G.color (h v) = F.color v}

/-- $\operatorname{tw}(F) \le w$: the underlying graph of `F` has a tree decomposition whose
bags have at most `w + 1` vertices. -/
def TreewidthAtMost (F : ColoredGraph) (w : ℕ) : Prop :=
  HasTreewidthAtMost F.graph w

end Lax119563.ColoredHomomorphisms
end

-- Lax119563.ParitySystems
section
namespace Lax119563.ParitySystems

/-- A *parity system* with variables of type `V`: homogeneous equations over `𝔽₂` in two or
three distinct variables, each given by its set of variables, and initial facts. -/
structure ParitySystem (V : Type*) where
  /-- The equations; `h` stands for `∑_{X ∈ h} X = 0`. -/
  equations : Set (Finset V)
  /-- Every equation involves two or three variables. -/
  card_equation : ∀ h ∈ equations, h.card = 2 ∨ h.card = 3
  /-- The initial facts `K₀`. -/
  initial : Set (V × ZMod 2)

namespace ParitySystem

variable {V : Type*} [DecidableEq V]

/-- The set `K_r` of facts known after round `r` of unit propagation. In round `r + 1`, an
equation `h` and a variable `X ∈ h` infer `X = ∑_{Y ∈ h \ {X}} b_Y` from known facts
`Y = b_Y` for all other variables `Y ∈ h`. -/
def known (P : ParitySystem V) : ℕ → Set (V × ZMod 2)
  | 0 => P.initial
  | r + 1 => P.known r ∪
      {f | ∃ h ∈ P.equations, f.1 ∈ h ∧ ∃ b : V → ZMod 2,
        (∀ Y ∈ h, Y ≠ f.1 → (Y, b Y) ∈ P.known r) ∧ f.2 = ∑ Y ∈ h.erase f.1, b Y}

/-- `K_r` contains a conflict. -/
def HasConflict (P : ParitySystem V) (r : ℕ) : Prop :=
  ∃ X, (X, 0) ∈ P.known r ∧ (X, 1) ∈ P.known r

/-- The conflict round `τ(P)`: the first round with a conflict, or `⊤ = ∞` if none occurs. -/
noncomputable def conflictRound (P : ParitySystem V) : ℕ∞ :=
  ⨅ (r : ℕ) (_ : P.HasConflict r), (r : ℕ∞)

end ParitySystem

end Lax119563.ParitySystems
end

-- Lax119563.ContradictionTrees
section
namespace Lax119563.ContradictionTrees

open Lax119563.ParitySystems

variable {V : Type*} [DecidableEq V]

/-- The fact `f` has a derivation tree in `P` with at most `s` nodes. Either `f` is an initial
fact, or `f = (X, ∑_{Y ∈ h \ {X}} b_Y)` is inferred from an equation `h ∋ X` and derivation
trees of the facts `(Y, b_Y)` with at most `s_Y` nodes each, where `1 + ∑_Y s_Y ≤ s`. -/
inductive HasDerivationWithin (P : ParitySystem V) : V × ZMod 2 → ℕ → Prop
  | initial {f : V × ZMod 2} {s : ℕ} (hf : f ∈ P.initial) (hs : 1 ≤ s) :
      HasDerivationWithin P f s
  | infer {X : V} {h : Finset V} {s : ℕ} (b : V → ZMod 2) (size : V → ℕ)
      (hh : h ∈ P.equations) (hX : X ∈ h)
      (children : ∀ Y ∈ h.erase X, HasDerivationWithin P (Y, b Y) (size Y))
      (hs : 1 + ∑ Y ∈ h.erase X, size Y ≤ s) :
      HasDerivationWithin P (X, ∑ Y ∈ h.erase X, b Y) s

/-- `P` has a contradiction tree with at most `s` nodes: derivation trees of `(X, 0)` and
`(X, 1)` for some variable `X`, with at most `s - 1` nodes in total. -/
def HasContradictionWithin (P : ParitySystem V) (s : ℕ) : Prop :=
  ∃ X : V, ∃ s₀ s₁ : ℕ, HasDerivationWithin P (X, 0) s₀ ∧ HasDerivationWithin P (X, 1) s₁ ∧
    1 + s₀ + s₁ ≤ s

end Lax119563.ContradictionTrees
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
open Lax119563.ParitySystems

namespace Lax119563.ImplicitParitySystems

/-- Block coordinates `𝔽₂^ℓ`. -/
abbrev BlockCoord (ℓ : ℕ) := Fin ℓ → ZMod 2

/-- Coordinates `ℭ = [k] × 𝔽₂^ℓ`. -/
abbrev Coord (k ℓ : ℕ) := Fin k × BlockCoord ℓ

variable {k ℓ w : ℕ}

/-- An array `(a_1, …, a_k)` of block coordinates is an *address* if its entries sum to zero. -/
def IsAddress (a : Fin k → BlockCoord ℓ) : Prop :=
  ∑ i, a i = 0

/-- The support `{(i, a_i) : i ∈ [k]}` of the address with array `a`. -/
def supp (a : Fin k → BlockCoord ℓ) : Finset (Coord k ℓ) :=
  Finset.univ.image fun i => (i, a i)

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

/-- The equation given by a schema for the address `a`, as its set of variables `X_{v, a'}`,
written as pairs `(v, a')`. -/
def equation : Schema k ℓ w → (Fin k → BlockCoord ℓ) → Finset (Fin w × (Fin k → BlockCoord ℓ))
  | binary u v _ σ τ, a => {(u, σ.act a), (v, τ.act a)}
  | ternary u v w' _ σ τ π, a => {(u, σ.act a), (v, τ.act a), (w', π.act a)}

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

/-- The parity system defined by an implicit parity system. -/
def toParitySystem (I : ImplicitParitySystem k ℓ) :
    ParitySystem (Fin I.numLocations × (Fin k → BlockCoord ℓ)) where
  equations := {h | ∃ e ∈ I.schemas, ∃ a, IsAddress a ∧ supp a ⊆ e.domain ∧ h = e.equation a}
  card_equation := by
    rintro h ⟨e, he, a, -, -, rfl⟩
    have hwf := I.schema_wellFormed e he
    cases e with
    | binary u v D σ τ =>
      left
      exact Finset.card_pair fun h => hwf.1 (congrArg Prod.fst h)
    | ternary u v w' D σ τ π =>
      right
      obtain ⟨huv, huw, hvw, -⟩ := hwf
      have h₁ : (u, σ.act a) ∉ ({(v, τ.act a), (w', π.act a)} : Finset _) := by
        simp only [Finset.mem_insert, Finset.mem_singleton, not_or]
        exact ⟨fun h => huv (congrArg Prod.fst h), fun h => huw (congrArg Prod.fst h)⟩
      rw [Schema.equation, Finset.card_insert_of_notMem h₁,
        Finset.card_pair fun h => hvw (congrArg Prod.fst h)]
  initial := {f | ∃ b, I.init f.1.1 = some b ∧ f.2 = b ∧
    IsAddress f.1.2 ∧ supp f.1.2 ⊆ I.domain f.1.1}

/-- The conflict round `τ(I)` of an implicit parity system. -/
noncomputable def conflictRound (I : ImplicitParitySystem k ℓ) : ℕ∞ :=
  I.toParitySystem.conflictRound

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
open Lax119563.ColoredGraphs

namespace Lax119563.PebbleGame

/-- A game state of the `m`-pebble game: the pebble pairs currently placed. -/
abbrev GameState (m : ℕ) (G H : ColoredGraph) := Fin m → Option (Fin G.n × Fin H.n)

/-- The placed pebble pairs `p_i ↦ q_i` form a partial isomorphism. -/
def IsPartialIso {m : ℕ} (G H : ColoredGraph) (S : GameState m G H) : Prop :=
  ∀ i j : Fin m, ∀ p q p' q', S i = some (p, q) → S j = some (p', q') →
    (p = p' ↔ q = q') ∧ (G.graph.Adj p p' ↔ H.graph.Adj q q') ∧ G.color p = H.color q

/-- Duplicator survives `r` further rounds of `BP_m(G, H)` from the game state `S`. -/
def SurvivesFrom {m : ℕ} (G H : ColoredGraph) : ℕ → GameState m G H → Prop
  | 0, _ => True
  | r + 1, S => ∀ i : Fin m, ∃ f : Fin G.n ≃ Fin H.n, ∀ p : Fin G.n,
      IsPartialIso G H (Function.update S i (some (p, f p))) ∧
        SurvivesFrom G H r (Function.update S i (some (p, f p)))

/-- Duplicator survives `r` rounds of `BP_m(G, H)`, started in the empty game state. -/
def DuplicatorSurvives (m r : ℕ) (G H : ColoredGraph) : Prop :=
  G.n = H.n ∧ SurvivesFrom (m := m) G H r (fun _ => none)

/-- Spoiler wins `BP_m(G, H)` within `r` rounds. -/
def SpoilerWinsWithin (m r : ℕ) (G H : ColoredGraph) : Prop :=
  ¬ DuplicatorSurvives m r G H

end Lax119563.PebbleGame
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

/-- **The row-space compiler.** Every implicit parity system with `k ≥ 3` blocks compiles to a
pair of colored graphs on which the bijective `(k+1)`-pebble game follows unit propagation:
Spoiler wins in `O_k(τ+1)` rounds if a conflict occurs in round `τ`, and Duplicator survives
`τ - 1` rounds. The graphs have `O(S)` vertices, and every distinguishing homomorphism count
from a graph of treewidth at most `k` yields a contradiction tree of comparable size. -/
axiom rowspace_compiler : ∃ C : ℕ, ∀ k : ℕ, 3 ≤ k → ∃ Cₖ : ℕ, ∀ ℓ : ℕ, 1 ≤ ℓ →
    ∀ I : ImplicitParitySystem k ℓ, ∃ G₀ G₁ : ColoredGraph,
      (∀ τ : ℕ, I.conflictRound = τ → SpoilerWinsWithin (k + 1) (Cₖ * (τ + 1)) G₀ G₁) ∧
      (∀ r : ℕ, (r : ℕ∞) + 1 ≤ I.conflictRound → DuplicatorSurvives (k + 1) r G₀ G₁) ∧
      G₀.n + G₁.n ≤ C * rowSpaceSize I ∧
      (∀ F : ColoredGraph, TreewidthAtMost F k → hom F G₀ ≠ hom F G₁ →
        HasContradictionWithin I.toParitySystem (5 * F.n + 1))

end Lax119563.RowSpaceCompiler
end
