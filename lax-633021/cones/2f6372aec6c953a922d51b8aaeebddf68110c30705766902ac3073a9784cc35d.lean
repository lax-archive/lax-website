-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Group.Defs
import Mathlib.Algebra.Order.Monoid.Unbundled.WithTop
import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Analysis.Convex.Hull
import Mathlib.Analysis.SpecialFunctions.Log.Base
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Log.NegMulLog
import Mathlib.Analysis.SpecialFunctions.Pow.NthRootLemmas
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Connectivity.Connected
import Mathlib.Combinatorics.SimpleGraph.DegreeSum
import Mathlib.Combinatorics.SimpleGraph.DeleteEdges
import Mathlib.Combinatorics.SimpleGraph.Finite
import Mathlib.Combinatorics.SimpleGraph.Maps
import Mathlib.Combinatorics.SimpleGraph.Sum
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Finite.Sum
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Lattice.Fold
import Mathlib.Data.Finset.Max
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Finset.Sigma
import Mathlib.Data.Finset.Sort
import Mathlib.Data.Finsupp.Defs
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Fin
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.List.Basic
import Mathlib.Data.List.Chain
import Mathlib.Data.List.Count
import Mathlib.Data.List.Dedup
import Mathlib.Data.List.FinRange
import Mathlib.Data.List.GetD
import Mathlib.Data.List.NodupEquivFin
import Mathlib.Data.List.OfFn
import Mathlib.Data.List.Sublists
import Mathlib.Data.NNRat.Lemmas
import Mathlib.Data.NNReal.Basic
import Mathlib.Data.Nat.Basic
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Nat.Find
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Nat.Log
import Mathlib.Data.Nat.Pairing
import Mathlib.Data.Nat.Size
import Mathlib.Data.Nat.Sqrt
import Mathlib.Data.Rat.Cast.Order
import Mathlib.Data.Rat.Defs
import Mathlib.Data.Rat.Floor
import Mathlib.Data.Real.Archimedean
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Basic
import Mathlib.Data.Set.Card
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse
import Mathlib.LinearAlgebra.Matrix.PosDef
import Mathlib.Logic.Equiv.Fin.Basic
import Mathlib.Logic.Equiv.Prod
import Mathlib.Tactic.DeriveFintype

-- Lax633021.LinearRelaxation
section
namespace Lax633021.LinearRelaxation

/-- The coordinate sets of the level-`r` relaxation. -/
abbrev Coordinate (n r : ℕ) := {A : Finset (Fin n) // A.card ≤ r + 2}

end Lax633021.LinearRelaxation
end

-- Lax633021.Entropy
section
namespace Lax633021
end Lax633021
end

-- Lax633021.WeightedIndependentSet
section
namespace Lax633021.WeightedIndependentSet

/-- A finite graph with rational vertex weights. -/
structure Instance where
  order : ℕ
  graph : SimpleGraph (Fin order)
  weights : Fin order → ℚ

/-- A vertex set in an explicitly specified finite ambient set. -/
abbrev Solution := (n : ℕ) × Finset (Fin n)

/-- Total weight of a vertex set. -/
def weight {n : ℕ} (w : Fin n → ℚ) (I : Finset (Fin n)) : ℚ :=
  ∑ v ∈ I, w v

/-- An independent set that achieves the requested multiplicative guarantee. -/
def IsApproximation {n : ℕ} (G : SimpleGraph (Fin n)) (w : Fin n → ℚ)
    (ε : ℚ) (I : Finset (Fin n)) : Prop :=
  G.IsIndepSet (I : Set (Fin n)) ∧
    ∀ J : Finset (Fin n), G.IsIndepSet (J : Set (Fin n)) →
      (1 - ε) * weight w J ≤ weight w I

end Lax633021.WeightedIndependentSet
end

-- Lax633021.WeightRounding
section
namespace Lax633021.WeightRounding

/-- The maximum of the vertex weights and zero. -/
def maximumWeight {n : ℕ} (w : Fin n → ℚ) : ℚ :=
  (insert 0 (Finset.univ.image w)).max' (Finset.insert_nonempty _ _)

/-- The weight unit used by the reduction. -/
def scale {n : ℕ} (w : Fin n → ℚ) (ε : ℚ) : ℚ :=
  ε * maximumWeight w / (2 * n)

/-- Multiplicities at a specified positive weight unit. -/
def roundedCopies {n : ℕ} (w : Fin n → ℚ) (τ : ℚ) : Fin n → ℕ :=
  fun v => ⌊w v / τ⌋₊

/-- The multiplicities chosen for the requested accuracy. -/
def copies {n : ℕ} (w : Fin n → ℚ) (ε : ℚ) : Fin n → ℕ :=
  roundedCopies w (scale w ε)

end Lax633021.WeightRounding
end

-- Lax633021.ComponentTable
section
namespace Lax633021.ComponentTable

variable {n m : ℕ} {Q : Type} [AddCommMonoid Q]

abbrev SetOfVertices (n : ℕ) := Finset (Fin n)

def mass (w : Fin n → ℕ) (S : SetOfVertices n) := ∑ v ∈ S, w v

def join (S : Fin m → SetOfVertices n) := Finset.univ.biUnion S

/-- The free sets in the children are disjoint from the new boundary. -/
structure Table (n m : ℕ) (Q : Type) [AddCommMonoid Q]
    (ok : SetOfVertices n → Prop) where
  heavy : SetOfVertices n
  part : Fin m → SetOfVertices n
  separate : ∀ i j, i ≠ j → Disjoint (part i) (part j)
  outside : ∀ i, Disjoint heavy (part i)
  state : Fin m → SetOfVertices n → Q
  tests : Set (Q → Prop)
  accepts : Q → Prop
  parent_test : accepts ∈ tests
  decode : ∀ S, (∀ i, S i ⊆ part i) →
    (ok (heavy ∪ join S) ↔ accepts (∑ i, state i (S i)))
  refs : Finset Q
  covers : ∀ J, ok J → heavy ⊆ J → ∀ i, state i (J ∩ part i) ∈ refs

variable {ok : SetOfVertices n → Prop} (B : Table n m Q ok)

end Lax633021.ComponentTable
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

-- Lax633021.CMSO
section
namespace Lax633021.CMSO

/-- The indices count the individual and set variables in scope. -/
inductive Formula : ℕ → ℕ → Type
  | equal {n k} (x y : Fin n) : Formula n k
  | vertex {n k} (x : Fin n) : Formula n k
  | incident {n k} (x e : Fin n) : Formula n k
  | mem {n k} (x : Fin n) (X : Fin k) : Formula n k
  | count {n k} (X : Fin k) (m : ℕ) (i : Fin (m + 1)) : Formula n k
  | neg {n k} (φ : Formula n k) : Formula n k
  | conj {n k} (φ ψ : Formula n k) : Formula n k
  | ex {n k} (φ : Formula (n + 1) k) : Formula n k
  | exSet {n k} (φ : Formula n (k + 1)) : Formula n k

abbrev Sentence := Formula 0 0

variable {V : Type} (G : SimpleGraph V)

abbrev Element := V ⊕ ↥G.edgeSet

def incidence : Element G → Element G → Prop
  | .inl v, .inr e => v ∈ e.val
  | _, _ => False

/-- A quantifier binds variable 0. A counting atom stores the modulus minus 1. -/
def eval {n k : ℕ} (φ : Formula n k) (x : Fin n → Element G)
    (X : Fin k → Set (Element G)) : Prop :=
  match φ with
  | .equal i j => x i = x j
  | .vertex i => ∃ v : V, x i = Sum.inl v
  | .incident i j => incidence G (x i) (x j)
  | .mem i j => x i ∈ X j
  | .count j m i => (X j).ncard % (m + 1) = i.val
  | .neg ψ => ¬ eval ψ x X
  | .conj ψ χ => eval ψ x X ∧ eval χ x X
  | .ex ψ => ∃ v, eval ψ (Fin.cons v x) X
  | .exSet ψ => ∃ S, eval ψ x (Fin.cons S X)

def Models (φ : Sentence) : Prop := eval G φ Fin.elim0 Fin.elim0

end Lax633021.CMSO
end

-- Lax560851.StructuralPresentation
section
namespace Lax560851.StructuralPresentation

universe u

/-- The universal shape of structurally finite data. -/
inductive Raw where
  | nat : Nat → Raw
  | pair : Raw → Raw → Raw
  deriving DecidableEq

namespace Raw

end Raw

/-- An encoder into the universal shape and a partial inverse. -/
structure Presentation (α : Type u) where
  toRaw : α → Raw
  fromRaw : Raw → Option α

/-- Package an injective structural map as a low-level presentation by
choosing a preimage on its range. This construction certifies no complexity
or constructor-structurality property of the supplied map. -/
noncomputable def presentationOf {α : Type u} (f : α → Raw) : Presentation α := by
  classical
  exact {
    toRaw := f
    fromRaw := fun raw =>
      if h : ∃ x, f x = raw then some (Classical.choose h) else none
  }

namespace Presentation

/-- Distinct values have distinct structural representations. -/
def Faithful {α : Type u} (P : Presentation α) : Prop :=
  Function.Injective P.toRaw

end Presentation

end Lax560851.StructuralPresentation
end

-- Lax560851.WordArena
section
namespace Lax560851.WordArena

open Lax560851.StructuralPresentation

universe u

/-- A finite array of unbounded natural-number words. -/
abbrev WordMemory := Array Nat

/-- A closed word array together with its distinguished root address. -/
structure WordImage where
  memory : WordMemory
  root : Nat
  deriving DecidableEq

namespace WordImage

/-- The distinguished Lax808846 input tape: root, followed by all arena words. -/
def toInput (I : WordImage) : List Nat := I.root :: I.memory.toList

/-- Tag of a natural-payload block. -/
def natTag : Nat := 0

/-- Tag of a binary-pair block. -/
def pairTag : Nat := 1

end WordImage

/-- Append the postorder arena of a raw value and return its root address. -/
def encodeInto : Raw → WordMemory → WordMemory × Nat
  | .nat payload, memory =>
      let address := memory.size
      (memory.push WordImage.natTag |>.push payload |>.push 0, address)
  | .pair left right, memory =>
      let (memory, leftAddress) := encodeInto left memory
      let (memory, rightAddress) := encodeInto right memory
      let address := memory.size
      (memory.push WordImage.pairTag |>.push leftAddress |>.push rightAddress, address)

/-- Distinguished closed postorder arena of a structural value. -/
def encodeRaw (raw : Raw) : WordImage :=
  let (memory, root) := encodeInto raw #[]
  { memory, root }

/-- Distinguished arena of a value through a named structural presentation. -/
def encode {α : Type u} (P : Presentation α) (x : α) : WordImage :=
  encodeRaw (P.toRaw x)

end Lax560851.WordArena
end

-- Lax759944.BinaryWordEncoding
section
set_option backward.isDefEq.respectTransparency false

namespace Lax759944.BinaryWordEncoding

/-- The finite alphabet used to encode lists of natural numbers. -/
inductive Symbol
  | separator
  | zero
  | one
  deriving DecidableEq, Fintype, Inhabited

/-- Encode one natural number, including the separator which begins it. -/
def encodeNat (n : ℕ) : List Symbol :=
  .separator :: n.bits.map (fun b => if b then .one else .zero)

/-- The canonical binary encoding of a finite list of natural numbers. -/
def encode (x : List ℕ) : List Symbol :=
  x.flatMap encodeNat

/-- The bit-size of a finite list of natural numbers. -/
def bitSize (x : List ℕ) : ℕ :=
  (encode x).length

end Lax759944.BinaryWordEncoding
end

-- Lax213208.OptimizationProblem
section
namespace Lax213208.OptimizationProblem

open scoped NNReal

open Lax560851.StructuralPresentation Lax560851.WordArena

open Lax759944.BinaryWordEncoding

inductive Direction
  | minimize
  | maximize

structure Problem (Instance Solution : Type*) where
  direction : Direction
  feasible : Instance → Solution → Prop
  value : Instance → Solution → ℝ≥0
  input : Presentation Instance
  output : Solution → List ℕ
  input_faithful : input.Faithful
  output_injective : Function.Injective output

variable {Instance Solution : Type*}

def inputWords (problem : Problem Instance Solution) (x : Instance) : List ℕ :=
  (encode problem.input x).toInput

def inputSize (problem : Problem Instance Solution) (x : Instance) : ℕ :=
  bitSize (inputWords problem x)

end Lax213208.OptimizationProblem
end

-- Lax633021.GraphClasses
section
namespace Lax633021
end Lax633021

namespace Lax633021.GraphClasses
end Lax633021.GraphClasses
end

-- Lax560851.StructuralCombinators
section
namespace Lax560851.StructuralCombinators

open Lax560851.StructuralPresentation

open Lax560851.StructuralPresentation.Presentation

universe u v

namespace Raw

end Raw

/-- Structural presentation of natural numbers. -/
def nat : Presentation Nat where
  toRaw := .nat
  fromRaw
    | .nat n => some n
    | _ => none

/-- Universal structural representation of a list. -/
def listToRaw {α : Type u} (P : Presentation α) : List α → StructuralPresentation.Raw
  | [] => .nat 0
  | x :: xs => .pair (P.toRaw x) (listToRaw P xs)

end Lax560851.StructuralCombinators
end

-- Lax633021.IndependentSetEncoding
section
namespace Lax633021.IndependentSetEncoding

open WeightedIndependentSet

open Lax560851.StructuralPresentation Lax560851.StructuralCombinators

open Lax759944.BinaryWordEncoding (bitSize)

open scoped Classical

/-- Canonical sign, absolute numerator, and denominator of a rational. -/
def encodeRational (q : ℚ) : List ℕ :=
  [if q.num < 0 then 1 else 0, q.num.natAbs, q.den]

/-- The length-`n` membership vector of the selected independent set. -/
def encodeOutput {n : ℕ} (I : Finset (Fin n)) : List ℕ :=
  List.ofFn fun v => if v ∈ I then 1 else 0

/-- Canonical graph-and-weight packet, without the accuracy parameter. -/
noncomputable abbrev encodeInstance {n : ℕ} (G : SimpleGraph (Fin n))
    (w : Fin n → ℚ) : List ℕ :=
  [n] ++ (List.ofFn fun u => List.ofFn fun v =>
    if G.Adj u v then 1 else 0).flatten ++
    (List.ofFn w).flatMap encodeRational

/-- Equal-length blocks can be separated without interpreting their contents. -/
private theorem blocks_injective {α β : Type*} (f : α → List β) (k : ℕ)
    (length : ∀ a, (f a).length = k) (injective : Function.Injective f) :
    ∀ xs ys : List α, xs.length = ys.length → xs.flatMap f = ys.flatMap f → xs = ys
  | [], [], _, _ => rfl
  | [], _ :: _, h, _ => nomatch h
  | _ :: _, [], h, _ => nomatch h
  | x :: xs, y :: ys, hlength, h =>
      let fields := List.append_inj h ((length x).trans (length y).symm)
      congrArg₂ List.cons (injective fields.1)
        (blocks_injective f k length injective xs ys (Nat.succ.inj hlength) fields.2)

private theorem blocks_length {α β : Type*} (f : α → List β) (k : ℕ)
    (length : ∀ a, (f a).length = k) (xs : List α) :
    (xs.flatMap f).length = xs.length * k :=
  calc
    (xs.flatMap f).length = (xs.map fun a => (f a).length).sum := List.length_flatMap
    _ = (xs.map fun _ => k).sum := congrArg (fun g => (xs.map g).sum) (funext length)
    _ = (List.replicate xs.length k).sum := congrArg List.sum List.map_const
    _ = xs.length * k := List.sum_replicate _ _

private theorem flag_injective (p q : Prop) [Decidable p] [Decidable q]
    (h : (if p then 1 else 0 : ℕ) = if q then 1 else 0) : p ↔ q :=
  ⟨fun hp => not_not.mp (fun hq => Nat.one_ne_zero
      ((if_pos hp).symm.trans (h.trans (if_neg hq)))),
   fun hq => not_not.mp (fun hp => Nat.one_ne_zero
      ((if_pos hq).symm.trans (h.symm.trans (if_neg hp))))⟩

private theorem signed_integer_injective : ∀ a b : ℤ,
    (if a < 0 then 1 else 0 : ℕ) = (if b < 0 then 1 else 0) →
    a.natAbs = b.natAbs → a = b
  | .ofNat _, .ofNat _, _, habs => congrArg Int.ofNat habs
  | .negSucc _, .negSucc _, _, habs => congrArg Int.negSucc (Nat.succ.inj habs)
  | .ofNat a, .negSucc b, hsign, _ => False.elim (Nat.zero_ne_one
      ((if_neg (not_lt.mpr (Int.natCast_nonneg a))).symm.trans
        (hsign.trans (if_pos (Int.negSucc_lt_zero b)))))
  | .negSucc a, .ofNat b, hsign, _ => False.elim (Nat.one_ne_zero
      ((if_pos (Int.negSucc_lt_zero a)).symm.trans
        (hsign.trans (if_neg (not_lt.mpr (Int.natCast_nonneg b))))))

private theorem rational_injective : Function.Injective encodeRational :=
  fun a b h =>
    let fields := List.cons.inj h
    let rest := List.cons.inj fields.2
    Rat.ext (signed_integer_injective a.num b.num fields.1 rest.1)
      (List.cons.inj rest.2).1

private theorem matrix_blocks {n : ℕ} (G : SimpleGraph (Fin n)) :
    (List.ofFn fun u => List.ofFn fun v => if G.Adj u v then 1 else 0).flatten =
      (List.ofFn fun u v => if G.Adj u v then 1 else 0).flatMap List.ofFn :=
  (congrArg List.flatten (List.map_ofFn (f := fun (u v : Fin n) => (if G.Adj u v then 1 else 0 : ℕ))
    (g := fun f : Fin n → ℕ => List.ofFn f))).symm

private theorem matrix_length {n : ℕ} (G : SimpleGraph (Fin n)) :
    (List.ofFn fun u => List.ofFn fun v => if G.Adj u v then 1 else 0).flatten.length = n*n :=
  (congrArg List.length (matrix_blocks G)).trans
    ((blocks_length List.ofFn n (fun _ => List.length_ofFn) _).trans
      (congrArg (· * n) List.length_ofFn))

private theorem matrix_injective {n : ℕ} (G H : SimpleGraph (Fin n))
    (h : (List.ofFn fun u => List.ofFn fun v => if G.Adj u v then 1 else 0).flatten =
      (List.ofFn fun u => List.ofFn fun v => if H.Adj u v then 1 else 0).flatten) : G = H :=
  let rows := blocks_injective List.ofFn n (fun _ => List.length_ofFn)
    List.ofFn_injective _ _ (List.length_ofFn.trans List.length_ofFn.symm)
    ((matrix_blocks G).symm.trans (h.trans (matrix_blocks H)))
  SimpleGraph.ext (funext fun u => funext fun v => propext
    (flag_injective _ _ (congrFun (congrFun (List.ofFn_injective rows) u) v)))

private theorem weights_injective {n : ℕ} (w z : Fin n → ℚ)
    (h : (List.ofFn w).flatMap encodeRational = (List.ofFn z).flatMap encodeRational) : w = z :=
  List.ofFn_injective (blocks_injective encodeRational 3 (fun _ => rfl)
    rational_injective _ _ (List.length_ofFn.trans List.length_ofFn.symm) h)

/-- The canonical packet determines all three mathematical instance fields. -/
private theorem encodeInstance_injective : Function.Injective
    (fun x : Instance => encodeInstance x.graph x.weights) :=
  fun x y h =>
    let order : x.order = y.order := (List.cons.inj h).1
    match x, y, order, h with
    | ⟨n,G,w⟩, ⟨_,H,z⟩, rfl, h =>
      let fields := List.append_inj (List.cons.inj h).2
        ((matrix_length G).trans (matrix_length H).symm)
      congrArg₂ (Instance.mk n) (matrix_injective G H fields.1) (weights_injective w z fields.2)

private theorem list_injective :
    ∀ xs ys : List ℕ, listToRaw nat xs = listToRaw nat ys → xs = ys
  | [], [], _ => rfl
  | [], _ :: _, h => nomatch h
  | _ :: _, [], h => nomatch h
  | _ :: xs, _ :: ys, h =>
      let fields := Lax560851.StructuralPresentation.Raw.pair.inj h
      congrArg₂ List.cons (Lax560851.StructuralPresentation.Raw.nat.inj fields.1)
        (list_injective xs ys fields.2)

/-- The standard structural-list representation of a weighted graph. -/
noncomputable def input : Presentation Instance :=
  presentationOf (fun x => listToRaw nat (encodeInstance x.graph x.weights))

/-- Distinct mathematical instances have distinct structural representations. -/
theorem input_faithful : input.Faithful :=
  fun _ _ h => encodeInstance_injective (list_injective _ _ h)

/-- A solution is written as its membership vector. -/
def output (s : Solution) : List ℕ := encodeOutput s.2

/-- The vector's length and entries determine its ambient set and vertices. -/
theorem output_injective : Function.Injective output :=
  fun ⟨n,_I⟩ ⟨m,J⟩ h =>
    let order : n = m := List.length_ofFn.symm.trans
      ((congrArg List.length h).trans List.length_ofFn)
    match m, order, J, h with
    | _, rfl, _J, h =>
      congrArg (Sigma.mk n) (Finset.ext (fun v => flag_injective _ _
        (congrFun (List.ofFn_injective h) v)))

end Lax633021.IndependentSetEncoding
end

-- Lax633021.MaxWeightIndependentSet
section
namespace Lax633021

open GraphClasses WeightedIndependentSet

open Lax213208.OptimizationProblem

namespace MaxWeightIndependentSet

/-- Total weight, clipped at zero to meet the nonnegative-objective convention. -/
def objectiveValue (x : Instance) (s : Solution) : NNReal :=
  if h : s.1 = x.order then
    Real.toNNReal (weight x.weights (h ▸ s.2))
  else 0

end MaxWeightIndependentSet

end Lax633021
end

-- Lax633021.InducedSubgraph
section
namespace Lax633021.InducedSubgraph

open Lax633021 Lax633021.GraphClasses Lax633021.WeightedIndependentSet

open Lax228581.Treewidth Lax213208.OptimizationProblem CMSO

def Allowed (r : ℕ) (φ : Sentence) (x : Instance) (S : Finset (Fin x.order)) : Prop :=
  let H := x.graph.induce (S : Set (Fin x.order))
  HasTreewidthAtMost H r ∧ Models H φ

def Feasible (r : ℕ) (φ : Sentence) (x : Instance) : Option Solution → Prop
  | some s => ∃ S, s = ⟨x.order, S⟩ ∧ Allowed r φ x S
  | none => ¬ ∃ S, Allowed r φ x S

def output : Option Solution → List ℕ
  | none => []
  | some s => 1 :: IndependentSetEncoding.output s

private theorem output_injective : Function.Injective output
  | none, none, _ => rfl
  | none, some _, h => nomatch h
  | some _, none, h => nomatch h
  | some _, some _, h => congrArg some (IndependentSetEncoding.output_injective (List.cons.inj h).2)

noncomputable def problem (r : ℕ) (φ : Sentence) : Problem Instance (Option Solution) where
  direction := .maximize
  feasible := Feasible r φ
  value x s := s.elim 0 (MaxWeightIndependentSet.objectiveValue x)
  input := IndependentSetEncoding.input
  output := output
  input_faithful := IndependentSetEncoding.input_faithful
  output_injective := output_injective

end Lax633021.InducedSubgraph
end

-- Lax633021.PositiveSupport
section
namespace Lax633021.PositiveSupport
end Lax633021.PositiveSupport
end

-- Lax213208.AlgorithmInput
section
namespace Lax213208.AlgorithmInput
end Lax213208.AlgorithmInput
end

-- Lax213208.Programs
section
namespace Lax213208.Programs
end Lax213208.Programs
end

-- Lax213208.RunningTime
section
namespace Lax213208.RunningTime
end Lax213208.RunningTime
end

-- Lax633021.EdgeSublinearSeparators
section
namespace Lax633021.EdgeSublinearSeparators
end Lax633021.EdgeSublinearSeparators
end

-- Lax633021.RecursionDepth
section
namespace Lax633021.RecursionDepth

open WeightedIndependentSet (IsApproximation)

/-- Number of balanced reductions needed to reach order at most one. -/
def depth (n : ℕ) : ℕ :=
  if n ≤ 1 then 0 else 1 + depth (2 * n / 3)
termination_by n
decreasing_by omega

end Lax633021.RecursionDepth
end

-- Lax633021.RoundedTargets
section
namespace Lax633021.RoundedTargets

open CMSO InducedSubgraph Lax633021.GraphClasses Lax633021.EdgeSublinearSeparators

open Lax633021.WeightedIndependentSet Lax633021.WeightRounding Lax633021.RecursionDepth

open Lax213208.Programs Lax213208.AlgorithmInput Lax213208.RunningTime

def accuracy (k : ℕ) : ℚ := 1 / (k + 1 : ℚ)

end Lax633021.RoundedTargets
end

-- Lax633021.WeightedCuts
section
namespace Lax633021.WeightedCuts
end Lax633021.WeightedCuts
end

-- Lax633021.WeightedTrace
section
namespace Lax633021.WeightedTrace
end Lax633021.WeightedTrace
end

-- Lax633021.WeightedMachine
section
namespace Lax633021.WeightedMachine

open CMSO InducedSubgraph RoundedTargets PositiveSupport WeightedTrace

open Lax633021.GraphClasses Lax633021.EdgeSublinearSeparators

open Lax633021.WeightedIndependentSet Lax633021.WeightRounding Lax633021.RecursionDepth

open Lax213208.Programs Lax213208.AlgorithmInput Lax213208.OptimizationProblem

def budget (c d N : ℕ) :=
  let L := Nat.log2 (N + 2) + 1
  let e := (c + 1) * L ^ (d + 1)
  ((N + 2) ^ e * 2 ^ (e ^ 2)) ^ (3 * L)

end Lax633021.WeightedMachine
end

-- Lax633021.BufferedEllipsoid
section
namespace Lax633021.BufferedEllipsoid

open Matrix

def scale {K : Type} [Field K] {n : ℕ} (z : Fin n → K) : Fin n → K := fun i => z i / (4 * (n : K))

end Lax633021.BufferedEllipsoid
end

-- Lax633021.RationalCutBuffer
section
namespace Lax633021.RationalCutBuffer
end Lax633021.RationalCutBuffer
end

-- Lax109476.LinearProgram
section
namespace Lax109476.LinearProgram
end Lax109476.LinearProgram
end

-- Lax109476.RationalCertificates
section
namespace Lax109476.RationalCertificates
end Lax109476.RationalCertificates
end

-- Lax109476.RationalEncoding
section
namespace Lax109476.RationalEncoding

open Lax109476.LinearProgram Lax109476.RationalCertificates

/-- Encode a reduced rational by sign, magnitude, and denominator. -/
def encodeRational (q : ℚ) : List ℕ :=
  [if q.num < 0 then 1 else 0, q.num.natAbs, q.den]

end Lax109476.RationalEncoding
end

-- Lax633021.RoundedOracleSearch
section
namespace Lax633021.RoundedOracleSearch

open BufferedEllipsoid (scale)

open Lax109476.RationalEncoding (encodeRational)

open Lax759944.BinaryWordEncoding (bitSize)

open Matrix

def steps (n B : ℕ) : ℕ := 4 * (n + 1) * (B * n + 1)

end Lax633021.RoundedOracleSearch
end

-- Lax633021.ExactSearch
section
namespace Lax633021.ExactSearch

open Matrix Lax633021.RoundedOracleSearch Lax633021.RationalCutBuffer

variable {n d m : ℕ} {R : Type}

def bound (d H : ℕ) := d.factorial * (d*H^2+1)^d

def factor (d H : ℕ) := d*H*(d*bound d H)+1

def growth (d H : ℕ) := (d*H+1)*factor d H+1

def denom (d H : ℕ) := 2 * growth d H ^ (d+1)

def bits (n H : ℕ) := Nat.size (8*n*(n*H)*denom (n+1) H) + 2

end Lax633021.ExactSearch
end

-- Lax633021.InterfaceTypes
section
namespace Lax633021.InterfaceTypes

open CMSO

structure Side (b : ℕ) where
  V : Type
  [finite : Finite V]
  vertex : V → Prop
  incident : V → V → Prop
  mark : V → Fin b → Prop

attribute [instance] Side.finite

variable {b : ℕ}

end Lax633021.InterfaceTypes
end

-- Lax633021.BoundaryPieces
section
namespace Lax633021.BoundaryPieces

open CMSO

structure Piece (b : ℕ) where
  V : Type
  [finite : Finite V]
  graph : SimpleGraph V
  label : Fin b ↪ V

attribute [instance] Piece.finite

variable {b : ℕ}

end Lax633021.BoundaryPieces
end

-- Lax633021.LinearPieces
section
namespace Lax633021.LinearPieces
end Lax633021.LinearPieces
end

-- Lax633021.BoundaryTables
section
namespace Lax633021.BoundaryTables

open BoundaryPieces LinearPieces CMSO

structure Context (b : ℕ) where
  V : Type
  [finite : Finite V]
  graph : SimpleGraph V
  edges : Fin b → V → Prop

attribute [instance] Context.finite

variable {b m : ℕ}

end Lax633021.BoundaryTables
end

-- Lax633021.GraphTables
section
namespace Lax633021.GraphTables
end Lax633021.GraphTables
end

-- Lax633021.ConnectedBags
section
namespace Lax633021
end Lax633021
end

-- Lax633021.EdgeDeletionWidth
section
namespace Lax633021
end Lax633021
end

-- Lax633021.VertexSplitting
section
namespace Lax633021
end Lax633021
end

-- Lax633021.SourceGraphs
section
namespace Lax633021
end Lax633021
end

-- Lax633021.WidthGrowth
section
namespace Lax633021
end Lax633021
end

-- Lax633021.RealSeparators
section
namespace Lax633021.RealSeparators
end Lax633021.RealSeparators
end

-- Lax633021.WeightedOracle
section
namespace Lax633021.WeightedOracle
end Lax633021.WeightedOracle
end

-- Lax633021.WeightedSearch
section
namespace Lax633021.WeightedSearch

open ComponentTable WeightedTrace WeightedCuts GraphTables

open WeightedOracle RealSeparators BoundaryTables CMSO ExactSearch

open Lax633021.GraphClasses Lax633021.LinearRelaxation

variable {n : ℕ}

def dim (n l : ℕ) := Fintype.card (Coordinate n l) + 2

def height (r : ℕ) (w : Fin n → ℕ) (k β : ℕ) :=
  let M := mass w Finset.univ
  2 + 2*M + k + β*(M*M) + 2*r*k*M

end Lax633021.WeightedSearch
end

-- Lax633021.WeightedRecursion
section
namespace Lax633021.WeightedRecursion

open ComponentTable WeightedTrace GraphTables BoundaryTables CMSO WeightedOracle

open WeightedSearch ExactSearch RealSeparators InducedSubgraph WeightedMachine

open Lax633021.GraphClasses Lax633021.EdgeSublinearSeparators

open Lax633021.WeightedIndependentSet Lax633021.RecursionDepth

def levels (n : ℕ) := max 1 (depth n)

def reciprocal (n k : ℕ) := (k+1)*(2*levels n)

def scale (n R D : ℕ) := 48 * (R+1) * (Nat.log2 (2*n)+1) * D

def order (a K ℓ : ℕ) := 2*(K+1)*(ℓ+1)^(4*a+2)

def threshold (r p D : ℕ) := 4*(r+1)*p*D

def steps (n p : ℕ) := 2*p*(Nat.log2 n+1)

variable {n : ℕ}

end Lax633021.WeightedRecursion
end

-- Lax633021.WeightedResources
section
namespace Lax633021.WeightedResources

open CMSO InducedSubgraph RoundedTargets WeightedMachine ComponentTable WeightedRecursion

open WeightedSearch ExactSearch Lax633021.WeightedIndependentSet

open Lax633021.WeightRounding (copies)

open Lax213208.OptimizationProblem (inputSize)

def searchSize (m H : ℕ) :=
  let B := bits m H
  let t := Lax633021.RoundedOracleSearch.steps m B
  m + H + B + (m+2)*t + (60 + 6*t + 14*m)

def states (c b : ℕ) := 2 ^ ((c*b+b+1)^2) + 1

noncomputable def localSize (a K R c r : ℕ) (φ : Sentence) (k : ℕ) (x : Instance) (j : ℕ) :=
  let n := x.order
  let D := reciprocal n k
  let ℓ := scale n R D
  let p := order a K ℓ
  let β := threshold r p D
  let s := steps n p
  let w := copies x.weights (accuracy k)
  inputSize (problem r φ) x + n + D + ℓ + p + β + s + mass w Finset.univ +
    states c (β * levels n) + searchSize (dim n (β+s)) (height r w j β) + 1

axiom bounds (a K R c r : ℕ) (φ : Sentence) (k e : ℕ) :
    ∃ C d, ∀ x : Instance, (∀ v, 0 ≤ x.weights v) →
      ∀ j ≤ mass (copies x.weights (accuracy k)) Finset.univ,
        (localSize a K R c r φ k x j ^ e) ^ (levels x.order + 1) ≤
          budget C d (inputSize (problem r φ) x)

end Lax633021.WeightedResources
end
