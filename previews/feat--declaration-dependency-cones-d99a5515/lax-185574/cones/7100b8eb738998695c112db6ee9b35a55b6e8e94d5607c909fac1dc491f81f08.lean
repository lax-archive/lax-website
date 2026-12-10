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
namespace Lax185574
end Lax185574

namespace Lax185574.GaifmanGraph
end Lax185574.GaifmanGraph
end

-- Lax185574.Partitions
section
namespace Lax185574.Partitions
end Lax185574.Partitions
end

-- Lax185574.Flips
section
namespace Lax185574.Flips
end Lax185574.Flips
end

-- Lax185574.Chains
section
namespace Lax185574.Chains
end Lax185574.Chains
end

-- Lax710763.Transductions
section
namespace Lax710763.Transductions.Transduction
end Lax710763.Transductions.Transduction

namespace Lax710763.Transductions

open FirstOrder

universe u v u' v'

/-- The relation symbols of the color language: `k` unary predicates. -/
inductive ColorRel (k : ℕ) : ℕ → Type
  | color (i : Fin k) : ColorRel k 1

/-- The language consisting of `k` unary color predicates and nothing
else. -/
def colorLanguage (k : ℕ) : Language :=
  ⟨fun _ => Empty, ColorRel k⟩
  deriving Language.IsRelational

/-- The language `L` expanded by `k` unary color predicates. -/
abbrev withColors (L : Language.{u, v}) (k : ℕ) : Language :=
  L.sum (colorLanguage k)

/-- The color sets `colors` as a structure of the color language:
`.color i` holds of the elements of `colors i`. -/
@[implicit_reducible]
def colorStructure {M : Type*} {k : ℕ} (colors : Fin k → Set M) :
    (colorLanguage k).Structure M where
  RelMap | .color i => fun x => x 0 ∈ colors i

end Lax710763.Transductions
end

-- Lax185574.Colorings
section
namespace Lax185574.Colorings

open FirstOrder FirstOrder.Language Lax710763.Transductions

universe z

variable {V : Type z}

/-- The expansion `G⁺` of the graph `G` by the color sets `colors`. -/
@[implicit_reducible]
def expansion (G : SimpleGraph V) {c : ℕ} (colors : Fin c → Set V) :
    (withColors Language.graph c).Structure V :=
  @Language.sumStructure _ _ V G.structure (colorStructure colors)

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

-- Lax185574.GraphBalls
section
namespace Lax185574.GraphBalls
end Lax185574.GraphBalls
end

-- Lax185574.MergeSequences
section
namespace Lax185574.MergeSequences
end Lax185574.MergeSequences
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
end Lax199508.NeighborhoodComplexity
end

-- Lax185574.VCDimension
section
namespace Lax185574
end Lax185574

namespace Lax185574.VCDimension
end Lax185574.VCDimension
end

-- Lax185574.BetterMergeSequences
section
namespace Lax185574.BetterMergeSequences

open FirstOrder FirstOrder.Language Lax710763.Transductions

open Lax185574.Graphs Lax185574.Algorithms

open Lax185574.Partitions Lax185574.MergeSequences Lax185574.Chains

open Lax185574.VCDimension Lax185574.Colorings Lax185574.FirstOrderTypes

universe z

variable {V : Type z}

/-- The stages of the merge sequence `ms` are definable by the formulas
`φeq` and `φR`: for every stage there are two color sets such that, in
the expansion of `G` by them, `φeq` defines the equivalence relation of
the partition and `φR` defines the relation of the stage. -/
def StagesDefinable (G : SimpleGraph V) (ms : List (Setoid V × SimpleGraph V))
    (φeq φR : (withColors Language.graph 2).Formula (Fin 2)) : Prop :=
  ∀ (t : ℕ) (ht : t < ms.length), ∃ colors : Fin 2 → Set V, ∀ x : Fin 2 → V,
    (@Formula.Realize _ V (expansion G colors) _ φeq x ↔ ms[t].1 (x 0) (x 1)) ∧
      (@Formula.Realize _ V (expansion G colors) _ φR x ↔ ms[t].2.Adj (x 0) (x 1))

end Lax185574.BetterMergeSequences
end
