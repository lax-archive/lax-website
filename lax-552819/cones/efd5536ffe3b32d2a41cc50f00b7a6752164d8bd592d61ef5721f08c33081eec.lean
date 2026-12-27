-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Lean.Elab.Deriving.Basic
import Lean.Elab.Deriving.Util
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Analysis.SpecialFunctions.BinaryEntropy
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Walk.Basic
import Mathlib.Computability.Partrec
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.ENat.Basic
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Sort
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.List.Lex
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Nat.Notation
import Mathlib.Data.Rat.Defs
import Mathlib.Data.Set.Card
import Mathlib.ModelTheory.Basic
import Mathlib.Order.Lattice.Nat
import Mathlib.Tactic
import Mathlib.Topology.UnitInterval

-- Lax552819.ColumnMasks
section
namespace Lax552819.ColumnMasks

open scoped Classical

variable {p : ℕ}

abbrev Index (p : ℕ) := Fin p → Fin p

end Lax552819.ColumnMasks
end

-- Lax552819.LocalColorings
section
namespace Lax552819.LocalColorings

variable {V : Type} {r : ℕ}

def Proper (F : SimpleGraph V) (S : Set V) (a : V → Fin r) : Prop :=
  ∀ u ∈ S, ∀ v ∈ S, F.Adj u v → a u ≠ a v

end Lax552819.LocalColorings
end

-- Lax552819.ObservationEntropy
section
namespace Lax552819.ObservationEntropy
end Lax552819.ObservationEntropy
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

-- Lax552819.InformationTransfer
section
namespace Lax552819.InformationTransfer
end Lax552819.InformationTransfer
end

-- Lax552819.SiteLabels
section
namespace Lax552819.SiteLabels

open LocalColorings

open scoped Classical

variable {V : Type} [Fintype V] {r : ℕ} (F : SimpleGraph V) (c : Fin r)

abbrev Color (V : Type) (r : ℕ) := V → Fin r

noncomputable def restrictTo (S : Set V) (a : Color V r) : Color V r :=
  fun v => if v ∈ S then a v else c

noncomputable def rows (S : Set V) : Finset (Color V r) :=
  Finset.univ.filter fun a => Proper F S a ∧ restrictTo c S a = a

end Lax552819.SiteLabels
end

-- Lax552819.SiteScores
section
namespace Lax552819.SiteScores

open SiteLabels ColumnMasks ObservationEntropy InformationTransfer

open scoped Classical

variable {V : Type} [Fintype V] {r p A b : ℕ}

structure Numbering (F : SimpleGraph V) (c : Fin r) (p : ℕ) where
  index : Set V → Color V r → Fin p
  label : Set V → Fin p → Option (Color V r)
  pad : Fin p
  none : ∀ S, label S pad = Option.none
  actual : ∀ S : Set V, S.ncard ≤ r → ∀ i a, label S i = some a →
    a ∈ rows F c S ∧ index S a = i
  correct : ∀ S : Set V, S.ncard ≤ r → ∀ a ∈ rows F c S, label S (index S a) = some a

noncomputable def positions {F : SimpleGraph V} {c : Fin r}
    (N : Numbering F c p) (S T : Set V) : Index p :=
  fun i => match N.label T i with
    | none => N.pad
    | some a => N.index S (restrictTo c S a)

end Lax552819.SiteScores
end
