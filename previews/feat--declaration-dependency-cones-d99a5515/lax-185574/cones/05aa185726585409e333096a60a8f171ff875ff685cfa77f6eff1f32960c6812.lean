-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Lean.Elab.Deriving.Basic
import Lean.Elab.Deriving.Util
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Walk.Basic
import Mathlib.Data.ENat.Basic
import Mathlib.Data.ENat.Lattice
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Finset.Sort
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.List.Basic
import Mathlib.Data.List.Lex
import Mathlib.Data.Nat.Notation
import Mathlib.Data.Rat.Defs
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Card
import Mathlib.Data.Setoid.Basic
import Mathlib.Logic.Embedding.Basic
import Mathlib.ModelTheory.Basic
import Mathlib.ModelTheory.Graph
import Mathlib.ModelTheory.Satisfiability
import Mathlib.ModelTheory.Semantics
import Mathlib.Order.Lattice.Nat

-- Lax185574.Encoding
section
namespace Lax185574.Encoding

universe u

/-- An encoding of the values of `α` as lists of natural numbers. -/
class Encode (α : Type u) where
  /-- The list of numbers encoding a value. -/
  encode : α → List ℕ

export Encode (encode)

section Deriving

open Lean Elab Command Meta Term Deriving

open Lean.Parser.Term

/-- The match expression of the derived encoding function: one
alternative per constructor, whose right-hand side is the constructor
number (if there are several constructors) followed by the encodings of
the explicit arguments that are not proofs. Recursive arguments are
encoded by a recursive call. -/
def mkEncodeMatch (ctx : Deriving.Context) (header : Header) (indVal : InductiveVal) :
    TermElabM Term := do
  let discrs ← mkDiscrs header indVal
  if indVal.ctors.isEmpty then
    return ← `(nomatch $(mkIdent header.targetNames[0]!):ident)
  let mut alts : Array (TSyntax ``matchAlt) := #[]
  for ctorName in indVal.ctors, ctorIdx in [0:indVal.ctors.length] do
    let ctorInfo ← getConstInfoCtor ctorName
    let alt : TSyntax ``matchAlt ← forallTelescopeReducing ctorInfo.type fun xs resultType => do
      let mut patterns : Array Term := #[]
      for _ in [0:indVal.numIndices] do
        patterns := patterns.push (← `(_))
      let mut ctorArgs : Array Term := #[]
      for _ in [0:indVal.numParams] do
        ctorArgs := ctorArgs.push (← `(_))
      let mut parts : Array Term := #[]
      if indVal.ctors.length > 1 then
        parts := parts.push (← `([$(quote ctorIdx)]))
      for i in [0:ctorInfo.numFields] do
        let x := xs[indVal.numParams + i]!
        let a := mkIdent (← mkFreshUserName `a)
        ctorArgs := ctorArgs.push a
        let decl ← x.fvarId!.getDecl
        let xTy ← whnf decl.type
        if ← isProp decl.type then
          continue
        unless decl.binderInfo.isExplicit do
          unless resultType.containsFVar x.fvarId! do
            throwError "deriving Encode: the implicit argument {decl.userName} of \
              {ctorName} is not determined by the type of the constructor"
          continue
        match xTy.getAppFn with
        | .const declName .. =>
          if declName == indVal.name then
            parts := parts.push (← `($(mkIdent ctx.auxFunNames[0]!) $a:ident))
          else
            parts := parts.push (← `(Encode.encode $a:ident))
        | _ => parts := parts.push (← `(Encode.encode $a:ident))
      patterns := patterns.push (← `(@$(mkIdent ctorName):ident $ctorArgs:term*))
      let rhs : Term ← if parts.isEmpty then `(([] : List Nat))
        else parts[1:].foldlM (fun acc p => `($acc ++ $p)) parts[0]!
      `(matchAltExpr| | $[$patterns:term],* => $rhs:term)
    alts := alts.push alt
  `(match $[$discrs],* with $alts:matchAlt*)

/-- The commands defining the encoding function of the inductive type
`declName` and its `Encode` instance. -/
def mkEncodeInstanceCmds (declName : Name) : TermElabM (Array Syntax) := do
  let ctx ← mkContext ``Encode "encode" declName
  if ctx.usePartial then
    throwError "deriving Encode: mutual and nested inductive types are not supported"
  let indVal := ctx.typeInfos[0]!
  let header ← mkHeader ``Encode 1 indVal
  let body ← mkEncodeMatch ctx header indVal
  let fn ← `(def $(mkIdent ctx.auxFunNames[0]!):ident $(header.binders):bracketedBinder* :
      List Nat := $body:term)
  return #[fn] ++ (← mkInstanceCmds ctx ``Encode #[declName])

/-- The deriving handler for `Encode`. -/
def mkEncodeHandler (declNames : Array Name) : CommandElabM Bool := do
  unless ← declNames.allM isInductive do
    return false
  for declName in declNames do
    let cmds ← liftTermElabM <| mkEncodeInstanceCmds declName
    cmds.forM elabCommand
  return true

initialize registerDerivingHandler ``Encode mkEncodeHandler

end Deriving

end Lax185574.Encoding
end

-- Lax185574.Graphs
section
namespace Lax185574.Graphs

/-- A graph on the vertices `0, 1, …, n - 1`. -/
structure Graph where
  /-- The number of vertices. -/
  n : ℕ
  /-- The adjacency relation. -/
  Adj : Fin n → Fin n → Prop
  /-- Adjacency is symmetric. -/
  symm : ∀ u v, Adj u v → Adj v u
  /-- No vertex is adjacent to itself. -/
  loopless : ∀ v, ¬ Adj v v

end Lax185574.Graphs
end

-- Lax185574.FirstOrderLogic
section
namespace Lax185574.FirstOrderLogic

open Lax185574.Graphs

/-- First-order formulas on graphs with colors from `K`, whose free
variables are among `x₀, …, x_{n-1}`. -/
inductive Formula (K : Type) : ℕ → Type
  /-- `xᵢ` and `xⱼ` are adjacent. -/
  | adj {n : ℕ} (i j : Fin n) : Formula K n
  /-- `xᵢ` and `xⱼ` are equal. -/
  | eq {n : ℕ} (i j : Fin n) : Formula K n
  /-- Negation. -/
  | not {n : ℕ} (φ : Formula K n) : Formula K n
  /-- Conjunction. -/
  | and {n : ℕ} (φ ψ : Formula K n) : Formula K n
  /-- `∃ xₙ φ`: some vertex can be assigned to `xₙ` so that `φ` holds. -/
  | ex {n : ℕ} (φ : Formula K (n + 1)) : Formula K n
  /-- `xᵢ` has the color `c`. -/
  | color {n : ℕ} (c : K) (i : Fin n) : Formula K n

/-- The formula `φ` holds in the graph `G` with the coloring `col`, when
the free variable `xᵢ` is assigned the vertex `a i`. -/
def Formula.Holds {K : Type} (G : Graph) (col : K → Set (Fin G.n)) :
    {n : ℕ} → Formula K n → (Fin n → Fin G.n) → Prop
  | _, .adj i j, a => G.Adj (a i) (a j)
  | _, .eq i j, a => a i = a j
  | _, .not φ, a => ¬ φ.Holds G col a
  | _, .and φ ψ, a => φ.Holds G col a ∧ ψ.Holds G col a
  | _, .ex φ, a => ∃ v : Fin G.n, φ.Holds G col (Fin.snoc a v)
  | _, .color c i, a => a i ∈ col c

/-- A sentence: a formula without colors and without free variables. -/
abbrev Sentence : Type := Formula Empty 0

/-- The sentence `φ` holds in the graph `G`. -/
def Models (G : Graph) (φ : Sentence) : Prop :=
  φ.Holds G Empty.elim Fin.elim0

@[inherit_doc] scoped infix:50 " ⊨ " => Models

end Lax185574.FirstOrderLogic
end

-- Lax3.FirstOrder
section
namespace Lax3
end Lax3

namespace Lax3.FirstOrder
end Lax3.FirstOrder

namespace Lax3.FirstOrder.FO
end Lax3.FirstOrder.FO

namespace Lax3.FirstOrder.Sat
end Lax3.FirstOrder.Sat

namespace Lax3.FirstOrder.rank
end Lax3.FirstOrder.rank

namespace Lax3.FirstOrder.FO.adj
end Lax3.FirstOrder.FO.adj

namespace Lax3.FirstOrder.FO.and
end Lax3.FirstOrder.FO.and

namespace Lax3.FirstOrder.FO.eq
end Lax3.FirstOrder.FO.eq

namespace Lax3.FirstOrder.FO.ex
end Lax3.FirstOrder.FO.ex

namespace Lax3.FirstOrder.FO.not
end Lax3.FirstOrder.FO.not
end

-- Lax185574.Encodings
section
namespace Lax185574.Encodings
end Lax185574.Encodings
end

-- Lax808846.Ram
section
namespace Lax808846
end Lax808846

namespace Lax808846.Ram
end Lax808846.Ram

namespace Lax808846.Ram.Instr
end Lax808846.Ram.Instr

namespace Lax808846.Ram.State
end Lax808846.Ram.State

namespace Lax808846.Ram.run
end Lax808846.Ram.run

namespace Lax808846.Ram.Instr.add
end Lax808846.Ram.Instr.add

namespace Lax808846.Ram.Instr.and
end Lax808846.Ram.Instr.and

namespace Lax808846.Ram.Instr.div
end Lax808846.Ram.Instr.div

namespace Lax808846.Ram.Instr.effect
end Lax808846.Ram.Instr.effect

namespace Lax808846.Ram.Instr.halt
end Lax808846.Ram.Instr.halt

namespace Lax808846.Ram.Instr.inputLength
end Lax808846.Ram.Instr.inputLength

namespace Lax808846.Ram.Instr.inputLoad
end Lax808846.Ram.Instr.inputLoad

namespace Lax808846.Ram.Instr.jeof
end Lax808846.Ram.Instr.jeof

namespace Lax808846.Ram.Instr.jump
end Lax808846.Ram.Instr.jump

namespace Lax808846.Ram.Instr.jzero
end Lax808846.Ram.Instr.jzero

namespace Lax808846.Ram.Instr.load
end Lax808846.Ram.Instr.load

namespace Lax808846.Ram.Instr.mul
end Lax808846.Ram.Instr.mul

namespace Lax808846.Ram.Instr.not
end Lax808846.Ram.Instr.not

namespace Lax808846.Ram.Instr.read
end Lax808846.Ram.Instr.read

namespace Lax808846.Ram.Instr.set
end Lax808846.Ram.Instr.set

namespace Lax808846.Ram.Instr.shiftl
end Lax808846.Ram.Instr.shiftl

namespace Lax808846.Ram.Instr.store
end Lax808846.Ram.Instr.store

namespace Lax808846.Ram.Instr.sub
end Lax808846.Ram.Instr.sub

namespace Lax808846.Ram.Instr.write
end Lax808846.Ram.Instr.write
end

-- Lax185574.Algorithms
section
namespace Lax185574.Algorithms
end Lax185574.Algorithms

namespace Lax185574.Algorithms.Algorithm
end Lax185574.Algorithms.Algorithm
end

-- Lax185574.GaifmanGraph
section
namespace Lax185574.GaifmanGraph

open FirstOrder FirstOrder.Language

universe u v z

variable {L : Language.{u, v}} {V : Type z} [L.Structure V]

/-- The vertices `u` and `v` of the graph `G` are within distance `d`:
some walk from `u` to `v` has length at most `d`. -/
def WithinDist {W : Type*} (G : SimpleGraph W) (d : ℕ) (u v : W) : Prop :=
  ∃ p : G.Walk u v, p.length ≤ d

end Lax185574.GaifmanGraph
end

-- Lax185574.Partitions
section
namespace Lax185574.Partitions

open Lax185574.Encoding

universe z

variable {V : Type z}

/-- `|X/𝒫|`: the number of parts of `P` that meet `X`. -/
noncomputable def partCount (P : Setoid V) (X : Set V) : ℕ :=
  (Quotient.mk P '' X).ncard

/-- The partition `𝒫_S` into atomic types over `S`: vertices of `S` are
singletons, and vertices outside `S` are grouped by their neighborhood
in `S`. -/
def atomicTypes (G : SimpleGraph V) (S : Set V) : Setoid V :=
  Setoid.ker fun v => (S ∩ {v}, S ∩ G.neighborSet v)

end Lax185574.Partitions
end

-- Lax185574.Flips
section
namespace Lax185574.Flips

open Lax185574.Partitions Lax185574.GaifmanGraph

universe z

variable {V : Type z}

/-- `H` is a `𝒫`-flip of `G`: for every pair of parts `𝒫(a)`, `𝒫(b)`,
adjacency in `H` between distinct vertices of these parts either agrees
with adjacency in `G` throughout, or with non-adjacency in `G`
throughout. -/
def IsFlip (G : SimpleGraph V) (P : Setoid V) (H : SimpleGraph V) : Prop :=
  ∀ a b : V,
    (∀ x y : V, P x a → P y b → x ≠ y → (H.Adj x y ↔ G.Adj x y)) ∨
      (∀ x y : V, P x a → P y b → x ≠ y → (H.Adj x y ↔ ¬ G.Adj x y))

/-- `dist_𝒫(u, v) ≤ r`: in every `𝒫`-flip of `G`, some walk from `u`
to `v` has length at most `r`. -/
def FlipWithinDist (G : SimpleGraph V) (P : Setoid V) (r : ℕ) (u v : V) : Prop :=
  ∀ H : SimpleGraph V, IsFlip G P H → WithinDist H r u v

/-- `Ball^𝒫_r(v)`: the vertices within distance `r` of `v` in every
`𝒫`-flip of `G`. -/
def flipBall (G : SimpleGraph V) (P : Setoid V) (r : ℕ) (v : V) : Set V :=
  {u | FlipWithinDist G P r v u}

end Lax185574.Flips
end

-- Lax185574.Chains
section
namespace Lax185574.Chains

open Lax185574.Partitions Lax185574.Flips

universe z

variable {V : Type z}

/-- `S` is a chain: `∅ = S₁ ⊆ ⋯ ⊆ S_m = V`. -/
def IsChain [Fintype V] (S : List (Finset V)) : Prop :=
  ∃ h : S ≠ [], S.head h = ∅ ∧ S.getLast h = Finset.univ ∧
    ∀ (t : ℕ) (ht : t + 1 < S.length), S[t] ⊆ S[t + 1]

/-- The radius-`r` width of the chain `S` in `G`: the largest number of
parts of `𝒫_{S_{t+1}}` that meet a radius-`r` ball in the metric of
`S_t`-flips. -/
noncomputable def chainWidth (G : SimpleGraph V) (r : ℕ) (S : List (Finset V)) : ℕ :=
  sSup {K | ∃ (t : ℕ) (ht : t + 1 < S.length) (v : V),
    K = partCount (atomicTypes G (S[t + 1] : Set V))
      (flipBall G (atomicTypes G (S[t] : Set V)) r v)}

end Lax185574.Chains
end

-- Lax185574.PartialGraphs
section
namespace Lax185574.PartialGraphs
end Lax185574.PartialGraphs

namespace Lax185574.PartialGraphs.PartialGraph
end Lax185574.PartialGraphs.PartialGraph

namespace Lax185574.PartialGraphs.Rel
end Lax185574.PartialGraphs.Rel

namespace Lax185574.PartialGraphs.PartialGraph.structure
end Lax185574.PartialGraphs.PartialGraph.structure

namespace Lax185574.PartialGraphs.Rel.color
end Lax185574.PartialGraphs.Rel.color

namespace Lax185574.PartialGraphs.Rel.edge
end Lax185574.PartialGraphs.Rel.edge

namespace Lax185574.PartialGraphs.Rel.nonEdge
end Lax185574.PartialGraphs.Rel.nonEdge
end

-- Lax185574.ConstructionSequences
section
namespace Lax185574.ConstructionSequences
end Lax185574.ConstructionSequences

namespace Lax185574.ConstructionSequences.Script
end Lax185574.ConstructionSequences.Script

namespace Lax185574.ConstructionSequences.Step
end Lax185574.ConstructionSequences.Step

namespace Lax185574.ConstructionSequences.Step.merge
end Lax185574.ConstructionSequences.Step.merge

namespace Lax185574.ConstructionSequences.Step.resolveNeg
end Lax185574.ConstructionSequences.Step.resolveNeg

namespace Lax185574.ConstructionSequences.Step.resolvePos
end Lax185574.ConstructionSequences.Step.resolvePos
end

-- Lax185574.ConstructionWidth
section
namespace Lax185574.ConstructionWidth
end Lax185574.ConstructionWidth
end

-- Lax710763.Transductions
section
namespace Lax710763
end Lax710763

namespace Lax710763.Transductions
end Lax710763.Transductions

namespace Lax710763.Transductions.ColorRel
end Lax710763.Transductions.ColorRel

namespace Lax710763.Transductions.Transduction
end Lax710763.Transductions.Transduction

namespace Lax710763.Transductions.colorStructure
end Lax710763.Transductions.colorStructure

namespace Lax710763.Transductions.ColorRel.color
end Lax710763.Transductions.ColorRel.color
end

-- Lax185574.Colorings
section
namespace Lax185574
end Lax185574

namespace Lax185574.Colorings
end Lax185574.Colorings
end

-- Lax185574.FirstOrderTypes
section
namespace Lax185574
end Lax185574

namespace Lax185574.FirstOrderTypes
end Lax185574.FirstOrderTypes

namespace Lax185574.FirstOrderTypes.quantifierRank
end Lax185574.FirstOrderTypes.quantifierRank
end

-- Lax185574.LocalDefinability
section
namespace Lax185574.LocalDefinability
end Lax185574.LocalDefinability
end

-- Lax199508.GraphClasses
section
namespace Lax199508
end Lax199508

namespace Lax199508.GraphClasses
end Lax199508.GraphClasses
end

-- Lax199508.NeighborhoodComplexity
section
namespace Lax199508.NeighborhoodComplexity

open Lax199508.GraphClasses

/-- The number of distinct neighborhood traces `N(v) ∩ A` that the
vertices of `G` leave on the vertex set `A`. -/
noncomputable def traceCount {V : Type*} (G : SimpleGraph V)
    (A : Set V) : ℕ :=
  {S : Set V | ∃ v : V, S = G.neighborSet v ∩ A}.ncard

end Lax199508.NeighborhoodComplexity
end

-- Lax185574.VCDimension
section
namespace Lax185574.VCDimension

open Lax199508.NeighborhoodComplexity

universe u

variable {V : Type u}

/-- The neighborhood complexity `π_G(k)`: the largest number of
neighborhood traces `N(v) ∩ S` on a set `S` of at most `k` vertices. -/
noncomputable def neighborhoodComplexity (G : SimpleGraph V) (k : ℕ) : ℕ :=
  sSup {m | ∃ S : Finset V, S.card ≤ k ∧ m = traceCount G (S : Set V)}

end Lax185574.VCDimension
end

-- Lax185574.ChainConstructionSequences
section
namespace Lax185574.ChainConstructionSequences

open Lax185574.Graphs Lax185574.Algorithms

open Lax185574.Chains Lax185574.VCDimension

open Lax185574.ConstructionSequences Lax185574.ConstructionWidth

open Lax185574.LocalDefinability

universe z

/-- The number `w_r = k_r · π_G(k_r)`, where `k_r` is the
radius-`(5r+1)` width of the chain `S`. -/
noncomputable def chainBound {V : Type z} (G : SimpleGraph V) (S : List (Finset V)) (r : ℕ) : ℕ :=
  chainWidth G (5 * r + 1) S * neighborhoodComplexity G (chainWidth G (5 * r + 1) S)

end Lax185574.ChainConstructionSequences
end
