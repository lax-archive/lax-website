-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Order.Archimedean.Real.Basic
import Mathlib.Algebra.Order.Floor.Semiring
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.ENat.Lattice
import Mathlib.Data.Finset.Sort
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Int.Basic
import Mathlib.Data.List.FinRange
import Mathlib.Data.Matrix.Basic
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Nat.Log
import Mathlib.Data.ZMod.Basic
import Mathlib.Data.ZMod.Defs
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

/-- The number of edges of a colored graph. -/
noncomputable def ColoredGraph.numEdges (G : ColoredGraph) : ℕ :=
  Nat.card G.graph.edgeSet

end Lax119563.ColoredGraphs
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
namespace Lax489179.TuringMachine

inductive Move
  | left
  | stay
  | right

def Move.offset : Move → ℤ
  | .left => -1
  | .stay => 0
  | .right => 1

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

structure Config (M : Machine) where
  state : Fin (M.states + 1)
  head : Fin (M.tapes + 1) → ℤ
  tape : Fin (M.tapes + 1) → ℤ → Fin (M.symbols + 3)
  answer : Option Bool

def init (M : Machine) (input : List Bool) : Config M where
  state := 0
  head := fun _ => 0
  tape := fun j z =>
    if j = 0 ∧ 0 ≤ z then
      match input[z.toNat]? with
      | none => 0
      | some false => 1
      | some true => 2
    else 0
  answer := none

/-- A halted configuration is unchanged, allowing a run to be padded. -/
def step (M : Machine) (coin : Bool) (c : Config M) : Config M :=
  match c.answer with
  | some _ => c
  | none =>
    match M.transition c.state (fun j => c.tape j (c.head j)) coin with
    | .halt b => { c with answer := some b }
    | .next q write move =>
      { state := q
        head := fun j => c.head j + (move j).offset
        tape := fun j z => if z = c.head j then write j else c.tape j z
        answer := none }

def run (M : Machine) : (t : ℕ) → (Fin t → Bool) → Config M → Config M
  | 0, _, c => c
  | t + 1, r, c => run M t (fun i => r i.succ) (step M (r 0) c)

def Deterministic (M : Machine) : Prop :=
  ∀ q scanned, M.transition q scanned false = M.transition q scanned true

end Lax489179.TuringMachine
end

-- Lax119563.DeterministicTime
section
open Lax489179.TuringMachine

namespace Lax119563.DeterministicTime

/-- The configuration of `M` after `t` steps on input `x`. -/
def runOn (M : Machine) (x : List Bool) (t : ℕ) : Config M :=
  run M t (fun _ => false) (init M x)

/-- `M` halts on input `x` within `t` steps: its answer is present after `t` steps. -/
def HaltsWithin (M : Machine) (x : List Bool) (t : ℕ) : Prop :=
  (runOn M x t).answer.isSome

/-- `M` computes `y` from `x` within `t` steps: it halts within `t` steps, and then tape `0`
holds `y` in the layout of an input. -/
def ComputesWithin (M : Machine) (x y : List Bool) (t : ℕ) : Prop :=
  HaltsWithin M x t ∧ (runOn M x t).tape 0 = (init M y).tape 0

end Lax119563.DeterministicTime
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
open Lax119563.ColoredGraphs

namespace Lax119563.BinaryEncodings

/-- The self-delimiting binary code of a natural number: its binary digits `d`, least
significant first, each written as `true, d`, followed by `false`. -/
def encodeNat (m : ℕ) : List Bool :=
  (Nat.bits m).flatMap (fun d => [true, d]) ++ [false]

/-- The code of a list of natural numbers: the concatenation of the codes of its entries. -/
def encodeNats (l : List ℕ) : List Bool :=
  l.flatMap encodeNat

open Classical in
/-- The edges `(u, v)` with `u < v` of a colored graph, in lexicographic order. -/
noncomputable def edgeList (G : ColoredGraph) : List (ℕ × ℕ) :=
  (List.finRange G.n).flatMap fun u =>
    ((List.finRange G.n).filter fun v => u < v ∧ G.graph.Adj u v).map fun v => ((u : ℕ), (v : ℕ))

/-- The description `n, χ(0), …, χ(n-1), m, u₁, v₁, …, u_m, v_m` of a colored graph. -/
noncomputable def graphDescription (G : ColoredGraph) : List ℕ :=
  G.n :: (List.finRange G.n).map G.color ++
    (edgeList G).length :: (edgeList G).flatMap fun e => [e.1, e.2]

/-- The binary encoding of a pair of colored graphs. -/
noncomputable def encodeGraphPair (G H : ColoredGraph) : List Bool :=
  encodeNats (graphDescription G ++ graphDescription H)

end Lax119563.BinaryEncodings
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

open Classical in
/-- The number `m_e` of rows of `B_e`: rows of `B` that are nonzero on `ℭ_e`. -/
noncomputable def numRows {w : ℕ} (e : Schema k ℓ w) : ℕ :=
  (Finset.univ.filter fun row => ∃ c ∈ e.domain, checkMatrix k ℓ row c ≠ 0).card

open Classical in
/-- The number `nnz(B_e)` of nonzero entries of `B_e`. -/
noncomputable def nnz {w : ℕ} (e : Schema k ℓ w) : ℕ :=
  ((Finset.univ ×ˢ e.domain).filter fun x => checkMatrix k ℓ x.1 x.2 ≠ 0).card

/-- `Λ = 1 + max ({0} ∪ {m_e : e ∈ 𝓔})`. -/
noncomputable def Λ (I : ImplicitParitySystem k ℓ) : ℕ :=
  1 + (I.schemas.map numRows).foldr max 0

/-- The size parameter `S = ∑_v |ℭ_v| + (k+1) ∑_e nnz(B_e)`. -/
noncomputable def matrixSize (I : ImplicitParitySystem k ℓ) : ℕ :=
  ∑ v, (I.domain v).card + (k + 1) * (I.schemas.map nnz).sum

/-- **The matrix compiler.** There is a construction `compile` of graph pairs from implicit
parity systems such that, for `k ≥ 3`, the bijective `(k+1)`-pebble game on the pair follows
unit propagation: Spoiler wins in `O_k(Λ(τ+1))` rounds if a conflict occurs in round `τ`, and
Duplicator survives `τ - 1` rounds. The graphs have `O(S)` vertices and at most three times
as many edges as vertices, and their encoding has length `O(S log (S + 2))`. A single deterministic machine computes the encoding of the pair
from the encoding of the system in time `O((H + S) log^c (H + S + 2))`. -/
axiom matrix_compiler :
    ∃ compile : ∀ {k ℓ : ℕ}, ImplicitParitySystem k ℓ → ColoredGraph × ColoredGraph,
      (∃ C : ℕ, ∀ k : ℕ, 3 ≤ k → ∃ Cₖ : ℕ, ∀ ℓ : ℕ, 1 ≤ ℓ →
        ∀ I : ImplicitParitySystem k ℓ,
          (∀ τ : ℕ, I.conflictRound = τ →
            SpoilerWinsWithin (k + 1) (Cₖ * Λ I * (τ + 1)) (compile I).1 (compile I).2) ∧
          (∀ r : ℕ, (r : ℕ∞) + 1 ≤ I.conflictRound →
            DuplicatorSurvives (k + 1) r (compile I).1 (compile I).2) ∧
          (compile I).1.n + (compile I).2.n ≤ C * matrixSize I ∧
          (compile I).1.numEdges + (compile I).2.numEdges ≤
            3 * ((compile I).1.n + (compile I).2.n) ∧
          (encodeGraphPair (compile I).1 (compile I).2).length ≤
            C * (matrixSize I + 1) * (Nat.log 2 (matrixSize I + 2) + 1)) ∧
      (∃ M : Machine, Deterministic M ∧ ∃ C c : ℕ, ∀ k : ℕ, 3 ≤ k → ∀ ℓ : ℕ, 1 ≤ ℓ →
        ∀ I : ImplicitParitySystem k ℓ,
          ComputesWithin M (encodeSystem I) (encodeGraphPair (compile I).1 (compile I).2)
            (C * (bitLength I + matrixSize I) *
              Nat.log 2 (bitLength I + matrixSize I + 2) ^ c))

end Lax119563.MatrixCompiler
end
