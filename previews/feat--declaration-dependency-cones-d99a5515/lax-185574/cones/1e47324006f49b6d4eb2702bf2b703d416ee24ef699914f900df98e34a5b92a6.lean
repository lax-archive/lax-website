-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Lean.Elab.Deriving.Basic
import Lean.Elab.Deriving.Util
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Metric
import Mathlib.Combinatorics.SimpleGraph.Walk.Basic
import Mathlib.Data.ENat.Basic
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Fin.VecNotation
import Mathlib.Data.Finset.Image
import Mathlib.Data.Finset.Sort
import Mathlib.Data.List.Basic
import Mathlib.Data.List.Lex
import Mathlib.Data.Nat.Notation
import Mathlib.Data.Rat.Defs
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Card
import Mathlib.ModelTheory.Basic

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
namespace Lax185574
end Lax185574

namespace Lax185574.GaifmanGraph
end Lax185574.GaifmanGraph
end

-- Lax185574.PartialGraphs
section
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

namespace Lax185574.PartialGraphs

open FirstOrder FirstOrder.Language

open Lax185574.GaifmanGraph

universe z

/-- A partial graph on the vertex type `V`: disjoint edges and
non-edges, and one color per vertex. -/
structure PartialGraph (V : Type z) where
  /-- The edges `E(G)`. -/
  edge : SimpleGraph V
  /-- The non-edges `N(G)`. -/
  nonEdge : SimpleGraph V
  /-- No pair is both an edge and a non-edge. -/
  disjoint : Disjoint edge nonEdge
  /-- The color of each vertex. -/
  color : V → ℕ

variable {V : Type z}

namespace PartialGraph

end PartialGraph

end Lax185574.PartialGraphs
end

-- Lax185574.ConstructionSequences
section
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

namespace Lax185574.ConstructionSequences

open Lax185574.PartialGraphs

universe z

variable {V : Type z}

/-- The pairs `P^G Q^G`: distinct vertices, one of color `P` and the
other of color `Q`. -/
def between (G : PartialGraph V) (P Q : ℕ) : SimpleGraph V :=
  SimpleGraph.fromRel fun x y => G.color x = P ∧ G.color y = Q

/-- `resolve⁺_{P,Q}(G)`: the unresolved pairs in `P^G Q^G` become
edges. -/
def resolvePos (G : PartialGraph V) (P Q : ℕ) : PartialGraph V where
  edge := G.edge ⊔ (between G P Q \ G.nonEdge)
  nonEdge := G.nonEdge
  disjoint := disjoint_sup_left.2 ⟨G.disjoint, disjoint_sdiff_self_left⟩
  color := G.color

/-- `resolve⁻_{P,Q}(G)`: the unresolved pairs in `P^G Q^G` become
non-edges. -/
def resolveNeg (G : PartialGraph V) (P Q : ℕ) : PartialGraph V where
  edge := G.edge
  nonEdge := G.nonEdge ⊔ (between G P Q \ G.edge)
  disjoint := disjoint_sup_right.2 ⟨G.disjoint, disjoint_sdiff_self_right⟩
  color := G.color

open Lax185574.Encoding

end Lax185574.ConstructionSequences
end

-- Lax185574.DistanceMatrix
section
namespace Lax185574.DistanceMatrix
end Lax185574.DistanceMatrix
end

-- Lax3.ColoredGraphs
section
namespace Lax3
end Lax3

namespace Lax3.ColoredGraphs
end Lax3.ColoredGraphs
end

-- Lax3.DistFO
section
namespace Lax3.DistFO.DRank
end Lax3.DistFO.DRank

namespace Lax3.DistFO.DistFO
end Lax3.DistFO.DistFO

namespace Lax3.DistFO.IsLocal
end Lax3.DistFO.IsLocal

namespace Lax3.DistFO.Sat
end Lax3.DistFO.Sat

namespace Lax3.DistFO.rename
end Lax3.DistFO.rename

namespace Lax3.DistFO.DistFO.adj
end Lax3.DistFO.DistFO.adj

namespace Lax3.DistFO.DistFO.and
end Lax3.DistFO.DistFO.and

namespace Lax3.DistFO.DistFO.color
end Lax3.DistFO.DistFO.color

namespace Lax3.DistFO.DistFO.distColorLt
end Lax3.DistFO.DistFO.distColorLt

namespace Lax3.DistFO.DistFO.distLe
end Lax3.DistFO.DistFO.distLe

namespace Lax3.DistFO.DistFO.eq
end Lax3.DistFO.DistFO.eq

namespace Lax3.DistFO.DistFO.exL
end Lax3.DistFO.DistFO.exL

namespace Lax3.DistFO.DistFO.exU
end Lax3.DistFO.DistFO.exU

namespace Lax3.DistFO.DistFO.not
end Lax3.DistFO.DistFO.not

namespace Lax3.DistFO

open Lax3.ColoredGraphs

/-- The lower horizon function ρ⁻ of the source: the largest radius a
distance atom of distance rank `(k, q)` may carry. -/
def rhoMinus (k q : ℕ) : ℕ := 9 ^ ((k + q + 1) * q)

/-- The upper horizon function ρ⁺ of the source: the largest radius a
local quantifier may guard at, one rank level in. -/
def rhoPlus (k q : ℕ) : ℕ := 9 ^ ((k + q) * (q + 1))

variable {L n : ℕ}

end Lax3.DistFO
end

-- Lax185574.DistanceLogic
section
namespace Lax185574.DistanceLogic
end Lax185574.DistanceLogic

namespace Lax185574.DistanceLogic.DistFO
end Lax185574.DistanceLogic.DistFO

namespace Lax185574.DistanceLogic.DistFO.DRank
end Lax185574.DistanceLogic.DistFO.DRank

namespace Lax185574.DistanceLogic.DistFO.IsAtom
end Lax185574.DistanceLogic.DistFO.IsAtom

namespace Lax185574.DistanceLogic.DistFO.Sat
end Lax185574.DistanceLogic.DistFO.Sat

namespace Lax185574.DistanceLogic.DistFO.and
end Lax185574.DistanceLogic.DistFO.and

namespace Lax185574.DistanceLogic.DistFO.color
end Lax185574.DistanceLogic.DistFO.color

namespace Lax185574.DistanceLogic.DistFO.distColorLt
end Lax185574.DistanceLogic.DistFO.distColorLt

namespace Lax185574.DistanceLogic.DistFO.distLe
end Lax185574.DistanceLogic.DistFO.distLe

namespace Lax185574.DistanceLogic.DistFO.edge
end Lax185574.DistanceLogic.DistFO.edge

namespace Lax185574.DistanceLogic.DistFO.eq
end Lax185574.DistanceLogic.DistFO.eq

namespace Lax185574.DistanceLogic.DistFO.exLocal
end Lax185574.DistanceLogic.DistFO.exLocal

namespace Lax185574.DistanceLogic.DistFO.nonEdge
end Lax185574.DistanceLogic.DistFO.nonEdge

namespace Lax185574.DistanceLogic.DistFO.not
end Lax185574.DistanceLogic.DistFO.not
end

-- Lax185574.TypeTrees
section
namespace Lax185574.TypeTrees
end Lax185574.TypeTrees

namespace Lax185574.TypeTrees.Node
end Lax185574.TypeTrees.Node

namespace Lax185574.TypeTrees.TypeTree
end Lax185574.TypeTrees.TypeTree

namespace Lax185574.TypeTrees.node
end Lax185574.TypeTrees.node
end

-- Lax185574.ResolveLift
section
namespace Lax185574.ResolveLift

open Lax185574.Encoding Lax185574.Algorithms

open Lax185574.PartialGraphs Lax185574.TypeTrees Lax185574.ConstructionSequences

open Lax185574.DistanceMatrix

open Lax3.DistFO (rhoMinus rhoPlus)

variable {n : ℕ}

/-- `resolve^±_{P,Q}(G)`, positive for `true`. -/
def resolveBy (G : PartialGraph (Fin n)) (s : Bool) (P Q : ℕ) : PartialGraph (Fin n) :=
  if s then resolvePos G P Q else resolveNeg G P Q

end Lax185574.ResolveLift
end
