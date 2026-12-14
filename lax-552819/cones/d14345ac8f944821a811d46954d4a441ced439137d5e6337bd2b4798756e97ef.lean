-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Lean.Elab.Deriving.Basic
import Lean.Elab.Deriving.Util
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Maps
import Mathlib.Combinatorics.SimpleGraph.Walk.Basic
import Mathlib.Computability.Partrec
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.ENat.Basic
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Finset.Sort
import Mathlib.Data.List.Lex
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Nat.Notation
import Mathlib.Data.Rat.Defs
import Mathlib.Data.Set.Card
import Mathlib.ModelTheory.Basic
import Mathlib.Order.Lattice.Nat
import Mathlib.Tactic.DeriveFintype

-- Lax434930.PolynomialTime
section
namespace Lax434930.PolynomialTime
end Lax434930.PolynomialTime
end

-- Lax429075.Encoding
section
namespace Lax429075.Encoding
end Lax429075.Encoding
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

-- Lax185574.PartialGraphs
section
namespace Lax185574.PartialGraphs
end Lax185574.PartialGraphs
end

-- Lax185574.ConstructionSequences
section
namespace Lax185574.ConstructionSequences
end Lax185574.ConstructionSequences
end

-- Lax185574.ConstructionWidth
section
namespace Lax185574.ConstructionWidth
end Lax185574.ConstructionWidth
end

-- Lax228581.TwinWidth
section
namespace Lax228581.TwinWidth
end Lax228581.TwinWidth
end

-- Lax552819.Widths
section
namespace Lax552819.Widths

open Lax185574.PartialGraphs Lax185574.ConstructionSequences Lax185574.ConstructionWidth

open Lax228581.TwinWidth Lax429075.Encoding Lax434930.PolynomialTime

structure Graph where
  n : ℕ
  nonempty : 0 < n
  edges : SimpleGraph (Fin n)

end Lax552819.Widths
end

-- Lax552819.ProjectionGames
section
namespace Lax552819.ProjectionGames
end Lax552819.ProjectionGames
end

-- Lax552819.PortFormulas
section
namespace Lax552819.PortFormulas
end Lax552819.PortFormulas
end

-- Lax552819.PortCatalog
section
namespace Lax552819.PortCatalog
end Lax552819.PortCatalog
end

-- Lax552819.PortEvents
section
namespace Lax552819.PortEvents

open Widths Lax185574.ConstructionWidth

abbrev Bits (m : ℕ) := Fin m → Bool

/-- All banks of a label are adjacent to one private guard, and every raw
word has the prescribed incidences with the common coordinate vertices. -/
structure RawVariable (G : Graph) (m q labels banks : ℕ) where
  site : (Fin m ⊕ (Fin labels × Fin q) ⊕ (Fin labels × Fin banks × Bits m)) ↪ Fin G.n
  guardAdj : ∀ b j w b' u, G.edges.Adj (site (.inr (.inr (b,j,w)))) (site (.inr (.inl (b',u)))) ↔ b = b'
  coordAdj : ∀ b j (w : Bits m) i, G.edges.Adj (site (.inr (.inr (b,j,w)))) (site (.inl i)) ↔ w i = true

def RawVariable.bank {G : Graph} {m q l h} (v : RawVariable G m q l h) (b : Fin l) (j : Fin h) (w : Bits m) :=
  v.site (.inr (.inr (b,j,w)))

def RawVariable.guard {G : Graph} {m q l h} (v : RawVariable G m q l h) (b : Fin l) (u : Fin q) :=
  v.site (.inr (.inl (b,u)))

end Lax552819.PortEvents
end

-- Lax552819.PortCircuit
section
namespace Lax552819.PortCircuit

open Widths ProjectionGames PortEvents PortFormulas PortCatalog

abbrev Port (G : Graph) (q : ℕ) := Fin q → Fin G.n

abbrev Signal (G : Graph) (m q : ℕ) := Fin m → Port G q

structure RawLink {G : Graph} {m q l h : ℕ} (v : RawVariable G m q l h) (b : Fin l)
    (A : Signal G m q) where
  group : Fin m → Fin q → Fin h
  injective : ∀ i, Function.Injective (A i)
  separate : ∀ i u j w, A i u ≠ v.bank b (group i j) w
  threshold : ∀ i u j w, G.edges.Adj (A i u) (v.bank b (group i j) w) ↔ j ≤ u

end Lax552819.PortCircuit
end

-- Lax552819.PortPhysical
section
namespace Lax552819.PortPhysical

open Widths PortEvents PortCircuit

def groups (m : ℕ) := (m+31)/32

def groupOf {m a : ℕ} (bound : a≤m) (i : Fin a) : Fin (groups m) := ⟨i.val/32, by
  have := i.isLt
  unfold groups
  omega⟩

structure Net (P X E : Type) (m l : ℕ) where
  arity : E → ℕ
  bound : ∀ e, arity e ≤ m
  input : E → Fin m → P
  target : (e : E) → Fin (arity e) → P
  inputInj : ∀ e, Function.Injective (input e)
  targetInj : ∀ e, Function.Injective (target e)
  disjoint : ∀ e i j, input e i ≠ target e j
  source : X → Fin l → Fin m → P
  guard : X → Fin l → P
  sourceInj : ∀ x b, Function.Injective (source x b)
  guardInj : ∀ x, Function.Injective (guard x)
  separate : ∀ x b i c, source x b i ≠ guard x c

inductive Vertex (P X E : Type) (m q l : ℕ)
  | state (port : P) (u : Fin q)
  | bank (e : E) (group : Fin (groups m)) (j : Fin q) (w : Bits m)
  | coordinate (x : X) (i : Fin m)
  | raw (x : X) (b : Fin l) (j : Fin (groups m*q)) (w : Bits m)
  | spare
  deriving DecidableEq, Fintype

def relation {P X E : Type} {m q l : ℕ} (d : Net P X E m l) :
    Vertex P X E m q l → Vertex P X E m q l → Prop
  | .bank e g j w, .state p u =>
    ((∃ t, groupOf (d.bound e) t=g) ∧ ∃ i,p=d.input e i ∧ w i=true) ∨
      ∃ t,p=d.target e t ∧ groupOf (d.bound e) t=g ∧ j≤u
  | .raw x b j _, .state p u =>
    p=d.guard x b ∨ ∃ i,p=d.source x b i ∧
      finProdFinEquiv.symm j = (groupOf le_rfl i,(finProdFinEquiv.symm j).2) ∧ (finProdFinEquiv.symm j).2≤u
  | .raw x _ _ w, .coordinate y i => x=y ∧ w i=true
  | _,_ => False

def graph {P X E : Type} {m q l N : ℕ} (d : Net P X E m l) (num : Vertex P X E m q l ≃ Fin N) : Graph :=
  ⟨N,(num .spare).isLt.bot_lt,(SimpleGraph.fromRel (relation d)).comap num.symm⟩

def port {P X E : Type} {m q l N : ℕ} {d : Net P X E m l} (num : Vertex P X E m q l ≃ Fin N)
    (p : P) : Port (graph d num) q := fun u => num (.state p u)

variable {P X E : Type} {m q l N : ℕ} (d : Net P X E m l) (num : Vertex P X E m q l ≃ Fin N)

axiom raw (x : X) : ∃ v : RawVariable (graph d num) m q l (groups m*q),
    (∀ b, v.guard b = port num (d.guard x b)) ∧
    ∀ b, Nonempty (RawLink v b fun i => port num (d.source x b i))

end Lax552819.PortPhysical
end
