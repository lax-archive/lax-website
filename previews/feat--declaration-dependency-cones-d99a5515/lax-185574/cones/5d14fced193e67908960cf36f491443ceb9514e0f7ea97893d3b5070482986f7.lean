-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Walk.Basic
import Mathlib.Data.ENat.Basic
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Finset.Sort
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.List.Lex
import Mathlib.Data.Nat.Notation
import Mathlib.Data.Rat.Defs
import Mathlib.Data.Set.Card
import Mathlib.Data.Setoid.Basic
import Mathlib.ModelTheory.Basic
import Mathlib.ModelTheory.Complexity
import Mathlib.ModelTheory.Graph
import Mathlib.ModelTheory.Satisfiability

-- Lax185574.FirstOrderTypes
section
namespace Lax185574
end Lax185574

namespace Lax185574.FirstOrderTypes
end Lax185574.FirstOrderTypes

namespace Lax185574.FirstOrderTypes.quantifierRank
end Lax185574.FirstOrderTypes.quantifierRank
end

-- Lax185574.AtomicTypes
section
namespace Lax185574.AtomicTypes

open FirstOrder FirstOrder.Language

open Lax185574.FirstOrderTypes

universe u

variable {V : Type u}

/-- The three atomic types of a pair of vertices in a graph, the set Π. -/
inductive PairType
  /-- The type `x = y`. -/
  | eq
  /-- The type `x ≠ y ∧ E(x, y)`. -/
  | adj
  /-- The type `x ≠ y ∧ ¬E(x, y)`. -/
  | nonAdj
  deriving DecidableEq

open Classical in
/-- The atomic type of the pair `(u, v)` in the graph `G`. -/
noncomputable def pairType (G : SimpleGraph V) (u v : V) : PairType :=
  if u = v then .eq else if G.Adj u v then .adj else .nonAdj

/-- `atp(v/p̄)`, as an element of `Π^s`: its `i`-th component is the
atomic type of the pair `(v, pᵢ)`. -/
noncomputable def atomicTypeOver (G : SimpleGraph V) {s : ℕ} (p : Fin s → V)
    (v : V) : Fin s → PairType :=
  fun i => pairType G v (p i)

end Lax185574.AtomicTypes
end

-- Lax185574.GaifmanGraph
section
namespace Lax185574
end Lax185574

namespace Lax185574.GaifmanGraph
end Lax185574.GaifmanGraph
end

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

-- Lax185574.DefinableFlips
section
namespace Lax185574.DefinableFlips

open Lax185574.AtomicTypes Lax185574.Flips Lax185574.Partitions

universe u

variable {V : Type u}

/-- `G ⊕ (p̄, R)`: two distinct vertices are adjacent if and only if
their adjacency in `G` differs from membership of the pair of their
atomic types over `p̄` in the symmetric relation `R`. -/
noncomputable def flipOver (G : SimpleGraph V) {s : ℕ} (p : Fin s → V)
    (R : (Fin s → PairType) → (Fin s → PairType) → Prop) : SimpleGraph V :=
  SimpleGraph.fromRel fun u v =>
    Xor (G.Adj u v) (R (atomicTypeOver G p u) (atomicTypeOver G p v))

end Lax185574.DefinableFlips
end

-- Lax185574.DefinableFlipFormula
section
namespace Lax185574.DefinableFlipFormula

open FirstOrder FirstOrder.Language

open Lax185574.AtomicTypes Lax185574.DefinableFlips

universe u

/-- **Definable flips are quantifier-free definable.** For a symmetric
relation `R` on atomic types over `s`-tuples, one quantifier-free
formula `E_{⊕R}(x, y, z̄)` defines the edges of `G ⊕ (p̄, R)` in `G`, for
every graph `G` and tuple `p̄`. -/
axiom exists_isQF_flipOver_formula (s : ℕ)
    (R : (Fin s → PairType) → (Fin s → PairType) → Prop)
    (hR : ∀ P Q, R P Q → R Q P) :
    ∃ φ : Language.graph.Formula (Fin 2 ⊕ Fin s), φ.IsQF ∧
      ∀ (V : Type u) (G : SimpleGraph V) (p : Fin s → V) (x y : V),
        (flipOver G p R).Adj x y ↔
          @Formula.Realize Language.graph V G.structure _ φ (Sum.elim ![x, y] p)

end Lax185574.DefinableFlipFormula
end
