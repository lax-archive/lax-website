-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Lean.Elab.Deriving.Basic
import Lean.Elab.Deriving.Util
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Basic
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
import Mathlib.Tactic
import Mathlib.Tactic.DeriveFintype

-- Lax434930.PolynomialTime
section
namespace Lax434930.PolynomialTime

/-- A finite binary string. -/
abbrev Word := List Bool

end Lax434930.PolynomialTime
end

-- Lax434930.NondeterministicPolynomialTime
section
namespace Lax434930.NondeterministicPolynomialTime
end Lax434930.NondeterministicPolynomialTime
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

-- Lax429075.CNF
section
namespace Lax429075.CNF
end Lax429075.CNF
end

-- Lax429075.Encoding
section
namespace Lax429075.Encoding

open CNF Lax434930.PolynomialTime

def encodeNat (n : ℕ) : Word := List.replicate n true ++ [false]

end Lax429075.Encoding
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

noncomputable def matrix (n : ℕ) (R : Fin n → Fin n → Prop) : Word := by
  classical
  exact (List.ofFn fun i => List.ofFn fun j => decide (R i j)).flatten

noncomputable def Graph.bits (G : Graph) : Word :=
  encodeNat G.n ++ matrix G.n G.edges.Adj

end Lax552819.Widths
end

-- Lax552819.Algorithms
section
namespace Lax552819.Algorithms

open Widths Lax434930.PolynomialTime Lax434930.NondeterministicPolynomialTime Lax429075.Encoding

abbrev Poly {X Y : Type} (input : X → Word) (output : Y → Word) (f : X → Y) :=
  Nonempty (Turing.TM2ComputableInPolyTime input output f)

structure Request where
  graph : Graph
  cutoff : Option ℕ

noncomputable def Request.bits (q : Request) : Word :=
  match q.cutoff with
  | none => false :: q.graph.bits
  | some t => true :: (encodeNat t ++ q.graph.bits)

end Lax552819.Algorithms
end

-- Lax552819.MCP
section
namespace Lax552819.MCP

open Lax429075.Encoding Lax434930.PolynomialTime

abbrev Input (l w : ℕ) := Fin l × Fin w

structure Circuit where
  lists : ℕ
  arity : ℕ
  gates : ℕ
  wires : ℕ
  nonempty : 0 < lists
  positive : 0 < arity
  output : Fin gates
  isOr : Fin gates → Bool
  source : Fin wires → (Input lists arity ⊕ Fin gates)
  target : Fin wires → Fin gates
  incoming : Function.Surjective target
  acyclic : ∃ rank : Fin gates → ℕ, ∀ e g, source e = .inr g → rank g < rank (target e)

namespace Circuit

abbrev I (C : Circuit) := Input C.lists C.arity

abbrev G (C : Circuit) := Fin C.gates

abbrev E (C : Circuit) := Fin C.wires

abbrev Variable (C : Circuit) := C.I ⊕ C.G

abbrev Choice (C : Circuit) := Fin C.lists → Finset (Fin C.arity)

def inputs (C : Circuit) := C.lists * C.arity

def size (C : Circuit) := C.inputs + C.gates + C.wires

variable (C : Circuit)

def value (X : C.Choice) (f : C.G → Prop) : C.Variable → Prop
  | .inl a => a.2 ∈ X a.1
  | .inr g => f g

def number : C.Variable → ℕ
  | .inl a => (finProdFinEquiv a).val
  | .inr g => C.inputs + g.val

end Circuit

end Lax552819.MCP
end

-- Lax552819.CircuitAccess
section
namespace Lax552819.CircuitAccess

open Lax552819.MCP Lax552819.Algorithms Lax434930.PolynomialTime

def Time (f : Word → ℕ) := Poly id id (fun x => List.replicate (f x) true)

structure Regular (C : Word → Circuit) : Prop where
  lists : Time fun z => (C z).lists
  arity : Time fun z => (C z).arity
  gates : Time fun z => (C z).gates
  wires : Time fun z => (C z).wires
  out : Time fun z => (C z).output.val
  kind : ∀ {x : Word → Word} {g : (z : Word) → (C (x z)).G}, Poly id id x →
    Time (fun z => (g z).val) → Poly id id (fun z => [(C (x z)).isOr (g z)])
  source : ∀ {x : Word → Word} {e : (z : Word) → (C (x z)).E}, Poly id id x →
    Time (fun z => (e z).val) → Time fun z => (C (x z)).number ((C (x z)).source (e z))
  target : ∀ {x : Word → Word} {e : (z : Word) → (C (x z)).E}, Poly id id x →
    Time (fun z => (e z).val) → Time fun z => ((C (x z)).target (e z)).val

end Lax552819.CircuitAccess
end

-- Lax552819.WireOrder
section
namespace Lax552819.WireOrder

open Finset Lax552819.MCP

structure Thread (α β : Type) where
  key : α → β
  num : α → ℕ
  inj : Function.Injective num

namespace Thread

variable {α β : Type} [Fintype α] (t : Thread α β)

def Before (a b : α) := t.key a = t.key b ∧ t.num a < t.num b

theorem pick (s : α → Prop) (h : ∃ a, s a) :
    ∃ b, s b ∧ ∀ a, s a → t.num a ≤ t.num b := by
  classical
  obtain ⟨a,ha⟩ := h
  obtain ⟨b,hb,top⟩ := exists_max_image (univ.filter s) t.num
    ⟨a,mem_filter.mpr ⟨mem_univ _,ha⟩⟩
  exact ⟨b,(mem_filter.mp hb).2,fun c hc => top c (mem_filter.mpr ⟨mem_univ _,hc⟩)⟩

noncomputable def prev (b : α) : Option α := by
  classical
  exact if h : ∃ a, t.Before a b then some (t.pick _ h).choose else none

noncomputable def last (surj : Function.Surjective t.key) (b : β) :=
  (t.pick (fun a => t.key a = b) (surj b)).choose

end Thread

def distribute (C : Circuit) : Thread C.E C.Variable :=
  ⟨C.source,Fin.val,Fin.val_injective⟩

def combine (C : Circuit) : Thread C.E C.G :=
  ⟨C.target,Fin.val,Fin.val_injective⟩

def protect (C : Circuit) : Thread C.I Unit :=
  ⟨fun _ => (),fun i => (finProdFinEquiv i).val,Fin.val_injective.comp finProdFinEquiv.injective⟩

noncomputable def finalWire (C : Circuit) := (combine C).last C.incoming

end Lax552819.WireOrder
end

-- Lax552819.WireNetwork
section
namespace Lax552819.WireNetwork

open Lax552819.MCP Lax552819.WireOrder

inductive Core (C : Circuit)
  | raw (i : C.I)
  | base (v : C.Variable)
  | fan (e : C.E)
  | join (e : C.E)
  | guard (i : C.I)
  deriving DecidableEq, Fintype

inductive Link (C : Circuit)
  | exit (i : C.I)
  | back (i : C.I)
  | watch (i : C.I)
  | copy (e : C.E)
  | pick (e : C.E)
  | carry (e : C.E)
  | result (g : C.G)
  deriving DecidableEq, Fintype

variable {C : Circuit}

open Core

def root (C : Circuit) : Core C := .base (.inr C.output)

noncomputable def copySrc (e : C.E) : Core C :=
  ((distribute C).prev e).elim (.base (C.source e)) .fan

noncomputable def carrySrc (e : C.E) : Core C :=
  ((combine C).prev e).elim (.fan e) .join

noncomputable def watchSrc (i : C.I) : Core C :=
  ((protect C).prev i).elim (root C) .guard

noncomputable def src : Link C → Core C
  | .exit i => .raw i
  | .back i => .guard i
  | .watch i => watchSrc i
  | .copy e => copySrc e
  | .pick e => .fan e
  | .carry e => carrySrc e
  | .result g => .join (finalWire C g)

def dst : Link C → Core C
  | .exit i => .base (.inl i)
  | .back i => .raw i
  | .watch i => .guard i
  | .copy e => .fan e
  | .pick e | .carry e => .join e
  | .result g => .base (.inr g)

/-- A mask fixes the half tested by this predecessor. -/
def mask : Link C → Option Bool
  | .pick e => if C.isOr (C.target e) then some false else none
  | .carry e => if C.isOr (C.target e) then some true else none
  | _ => none

variable {s : ℕ}

inductive Site (C : Circuit) (s : ℕ)
  | core (u : Core C)
  | strand (a : Link C) (j : Fin s)
  deriving DecidableEq, Fintype

open Site

abbrev Seg (C : Circuit) (s : ℕ) := Link C × Fin (s+1)

noncomputable def tail (d : Seg C s) : Site C s :=
  if h : d.2.val = 0 then .core (src d.1) else .strand d.1 ⟨d.2.val-1,by omega⟩

def head (d : Seg C s) : Site C s :=
  if h : d.2.val < s then .strand d.1 ⟨d.2.val,h⟩ else .core (dst d.1)

def face (d : Seg C s) : Option Bool := if d.2.val < s then none else mask d.1

end Lax552819.WireNetwork
end

-- Lax552819.StateModel
section
namespace Lax552819.StateModel

open Lax552819.MCP Lax552819.Widths Lax552819.WireNetwork

variable {C : Circuit} {s m y : ℕ}

abbrev J (m : ℕ) := Bool × Fin m

abbrev Label (m y : ℕ) := J m × Fin y

abbrev State (m y : ℕ) := Label m y × Label m y

def side (m y : ℕ) := 2*m*y

def place (a : Label m y) : Fin (side m y) :=
  finProdFinEquiv (finProdFinEquiv (finTwoEquiv.symm a.1.1, a.1.2), a.2)

def bit (a : Label m y) (j : Fin m) := ((place a).val+1).testBit j.val

def field (a : State m y) (b : Bool) := if b then a.1 else a.2

def slot (a : State m y) := a.1.1

def raw : Site C s → Option C.I
  | .core (.raw i) => some i
  | _ => none

def reads (d : Seg C s) (j : J m) (a : State m y) : Bool :=
  bit (field a (if (raw (head d)).isSome then true else (face d).getD j.1)) j.2

inductive Vertex (C : Circuit) (s m y : ℕ)
  | node (u : Site C s) (a : State m y)
  | pin (l : Fin C.lists) (j : Fin m)
  deriving DecidableEq, Fintype

open Vertex

noncomputable def relation : Vertex C s m y → Vertex C s m y → Prop
  | .node u a,.node v b => ∃ d, tail d = u ∧ head d = v ∧ reads d (slot a) b = true
  | .pin l j,.node v b => ∃ i, raw v = some i ∧ i.1 = l ∧ bit b.2 j = true
  | _,_ => False

noncomputable def graph (C : Circuit) (s m y : ℕ) : SimpleGraph (Vertex C s m y) :=
  SimpleGraph.fromRel relation

/-- The same graph after numbering the vertices. -/
def Named (C : Circuit) (s m y : ℕ) (G : Graph) :=
  ∃ f : Vertex C s m y ≃ Fin G.n, ∀ v w, G.edges.Adj (f v) (f w) ↔ (graph C s m y).Adj v w

end Lax552819.StateModel
end

-- Lax552819.StatePrinting
section
namespace Lax552819.StatePrinting

open MCP Algorithms CircuitAccess Widths StateModel Lax434930.PolynomialTime

axiom print_graph {C : Word → Circuit} {s m y : Word → ℕ} (access : Regular C)
    (hs : Time s) (hm : Time m) (hy : Time y)
    (ps : ∀ z, 0 < s z) (pm : ∀ z, 0 < m z) (py : ∀ z, 0 < y z) :
    ∃ f : Word → Graph, Poly id Graph.bits f ∧
      (∀ k : Word → ℕ, Time k → Poly id Request.bits fun z => ⟨f z,some (k z)⟩) ∧
      ∀ z, Named (C z) (s z) (m z) (y z) (f z) ∧
        (f z).n ≤ 3*(C z).size*(s z+1)*side (m z) (y z)^2 + (C z).lists*m z

end Lax552819.StatePrinting
end
