-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Lean.Elab.Deriving.Basic
import Lean.Elab.Deriving.Util
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Maps
import Mathlib.Combinatorics.SimpleGraph.Walk.Basic
import Mathlib.Computability.Partrec
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.ENat.Basic
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Finset.Sort
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.List.Lex
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Nat.Log
import Mathlib.Data.Nat.Notation
import Mathlib.Data.Rat.Defs
import Mathlib.Data.Set.Card
import Mathlib.Data.ZMod.Basic
import Mathlib.InformationTheory.Hamming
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

-- Lax552819.Algorithms
section
namespace Lax552819.Algorithms
end Lax552819.Algorithms
end

-- Lax552819.ProjectionGames
section
namespace Lax552819.ProjectionGames
end Lax552819.ProjectionGames
end

-- Lax552819.GridReduction
section
namespace Lax552819.GridReduction
end Lax552819.GridReduction
end

-- Lax552819.TupleCycles
section
namespace Lax552819.TupleCycles
end Lax552819.TupleCycles
end

-- Lax552819.GridCircuit
section
namespace Lax552819.GridCircuit
end Lax552819.GridCircuit
end

-- Lax552819.GridPhysical
section
namespace Lax552819.GridPhysical
end Lax552819.GridPhysical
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

end Lax552819.PortEvents
end

-- Lax552819.PortCircuit
section
namespace Lax552819.PortCircuit
end Lax552819.PortCircuit
end

-- Lax552819.PortPhysical
section
namespace Lax552819.PortPhysical

open Widths PortEvents PortCircuit

def groups (m : ℕ) := (m+31)/32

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

variable {P X E : Type} {m q l N : ℕ} (d : Net P X E m l) (num : Vertex P X E m q l ≃ Fin N)

end Lax552819.PortPhysical
end

-- Lax552819.PortPaths
section
set_option synthInstance.maxSize 1024

namespace Lax552819.PortPaths

open Widths PortCircuit PortPhysical

inductive Sink (S X J : Type) (m l : ℕ)
  | full (s : S)
  | pin (j : J) (i : Fin m)
  | guard (x : X) (b : Fin l)
  deriving Fintype,DecidableEq

structure Plan (S X J E : Type) (m l : ℕ) where
  start : E→S
  stop : E→Sink S X J m l
  formulaOut : J→S
  rawOut : X→Fin l→S

inductive Name (S X J E : Type) (m l d : ℕ)
  | full (s : S) (i : Fin m)
  | pin (j : J) (i : Fin m)
  | guard (x : X) (b : Fin l)
  | relay (e : E) (t : Fin (d+1)) (i : Fin m)
  deriving Fintype,DecidableEq

inductive Link (E J : Type) (d : ℕ)
  | enter (e : E)
  | next (e : E) (t : Fin d)
  | leave (e : E)
  | formula (j : J)
  deriving Fintype,DecidableEq

variable {S X J E : Type} {m l q N : ℕ} (p : Plan S X J E m l) (hm : 0<m) (d : ℕ)

abbrev V := Vertex (Name S X J E m l d) X (Link E J d) m q l

variable (num : V (S:=S) (X:=X) (J:=J) (E:=E) (m:=m) (l:=l) (q:=q) d ≃ Fin N)

end Lax552819.PortPaths
end

-- Lax552819.PortTrees
section
set_option synthInstance.maxSize 1024

namespace Lax552819.PortTrees

open PortCatalog PortFormulas

variable {m : ℕ} {A : Type}

inductive Op (m : ℕ) (A V : Type)
  | atom (a : A)
  | node (child : Fin m→V)
  deriving DecidableEq

open Widths PortCircuit

variable {G : Graph} {q : ℕ}

end Lax552819.PortTrees
end

-- Lax552819.PortProgram
section
set_option synthInstance.maxSize 1024

namespace Lax552819.PortProgram

open Widths PortCircuit PortPhysical PortPaths PortTrees

variable {X : Type} {m l v f n q N : ℕ}

abbrev Atom (X : Type) (l : ℕ) := X×Fin l

structure Program (X : Type) (m l v f : ℕ) where
  op : Fin v→Op m (Atom X l) (Fin v)
  root : Fin f→Fin v

abbrev Leaf (c : Program X m l v f) := {s : Fin v × Atom X l // c.op s.1=.atom s.2}

abbrev Gate (c : Program X m l v f) := {s : Fin v × (Fin m→Fin v) // c.op s.1=.node s.2}

inductive SignalName (X : Type) (l v f n : ℕ)
  | raw (a : Atom X l)
  | copy (a : Atom X l) (i : Fin (v+1))
  | expr (j : Fin v)
  | collect (i : Fin (f+1))
  | output
  | send (i : Fin (n+1))
  | entry (a : Atom X l)
  deriving Fintype,DecidableEq

inductive Routes (A L B : Type) (m v f n : ℕ)
  | raw (a : A)
  | copy (a : A) (i : Fin v)
  | leaf (j : L)
  | child (j : B) (i : Fin m)
  | prev (i : Fin f)
  | term (i : Fin f)
  | last | distribute
  | next (i : Fin n)
  | entry (a : A)
  | guard (a : A)
  deriving Fintype,DecidableEq

abbrev Wire (c : Program X m l v f) (n : ℕ) := Routes (Atom X l) (Leaf c) (Gate c) m v f n

variable (c : Program X m l v f) (ix : Atom X l≃Fin n) (hm : 0<m) (d : ℕ)

abbrev V (c : Program X m l v f) (n d q : ℕ) := PortPaths.V (S:=SignalName X l v f n) (X:=X) (J:=Gate c) (E:=Wire c n) (m:=m) (l:=l) (q:=q) d

variable (num : V c n d q ≃ Fin N)

end Lax552819.PortProgram
end

-- Lax552819.PortAssembly
section
namespace Lax552819.PortAssembly
end Lax552819.PortAssembly
end

-- Lax552819.ForestOrder
section
namespace Lax552819.ForestOrder
end Lax552819.ForestOrder
end

-- Lax552819.GridCodes
section
namespace Lax552819.GridCodes
end Lax552819.GridCodes
end

-- Lax552819.GridInstance
section
namespace Lax552819.GridInstance

open Widths GridPhysical GridCodes GridCircuit GridReduction TupleCycles

/-- Mixed-radix numbering of the state, cell, private marker and segment constructors. -/
structure Numbered (α : Type) where
  size : ℕ
  equiv : α ≃ Fin size

def digit (n : ℕ) : Numbered (Fin n) := ⟨n,Equiv.refl _⟩

def sole : Numbered Unit := ⟨1,finOneEquiv.symm⟩

def add {α β : Type} (a : Numbered α) (b : Numbered β) : Numbered (α ⊕ β) :=
  ⟨a.size+b.size,(Equiv.sumCongr a.equiv b.equiv).trans finSumFinEquiv⟩

def pair {α β : Type} (a : Numbered α) (b : Numbered β) : Numbered ((_ : α) × β) :=
  ⟨a.size*b.size,(Equiv.sigmaEquivProd _ _).trans ((Equiv.prodCongr a.equiv b.equiv).trans finProdFinEquiv)⟩

def transport {α β : Type} (e : α ≃ β) (a : Numbered β) : Numbered α := ⟨a.size,e.trans a.equiv⟩

end Lax552819.GridInstance
end

-- Lax552819.PortNumber
section
set_option synthInstance.maxSize 2048

namespace Lax552819.PortNumber

open PortProgram PortAssembly PortPaths PortPhysical ProjectionGames GridInstance ForestOrder

variable {X : Type} {m l v f n : ℕ} (c : Program X m l v f)

noncomputable def physical {P W : Type} (p : Numbered P) (x : Numbered X) (w : Numbered W) (m q l : ℕ) :
    Numbered (Vertex P X W m q l) :=
  let word : Numbered (PortEvents.Bits m):=⟨_,Fintype.equivFin _⟩
  transport (Vertex.proxyTypeEquiv _ _ _ _ _ _).symm <|
    add (pair p (digit q)) (add (pair w (pair (digit (groups m)) (pair (digit q) word)))
      (add (pair x (digit m)) (add (pair x (pair (digit l) (pair (digit (groups m*q)) word))) sole)))

open Lax434930.PolynomialTime Lax429075.Encoding Algorithms

end Lax552819.PortNumber
end
