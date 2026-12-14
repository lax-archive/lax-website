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
import Mathlib.Data.ZMod.Basic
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

-- Lax429075.Satisfiability
section
namespace Lax429075.Satisfiability
end Lax429075.Satisfiability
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

open Lax434930.PolynomialTime Lax429075.Encoding Lax429075.Satisfiability Algorithms

structure Game where
  leftSize : ℕ
  rightSize : ℕ
  edgeCount : ℕ
  leftAlphabet : ℕ
  rightAlphabet : ℕ
  edges_pos : 0 < edgeCount
  left_pos : 0 < leftAlphabet
  right_pos : 0 < rightAlphabet
  left : Fin edgeCount → Fin leftSize
  right : Fin edgeCount → Fin rightSize
  project : Fin edgeCount → Fin leftAlphabet → Fin rightAlphabet

end Lax552819.ProjectionGames
end

-- Lax552819.LocalTests
section
namespace Lax552819.LocalTests
end Lax552819.LocalTests
end

-- Lax552819.PortFormulas
section
namespace Lax552819.PortFormulas

open ProjectionGames LocalTests

inductive Formula (m : ℕ) (A : Type)
  | leaf (a : A)
  | gate (children : Fin m → Formula m A)

def Strong {m : ℕ} {A : Type} (live : A → Prop) : Formula m A → Prop
  | .leaf a => live a
  | .gate f => ∃ I : Finset (Fin m), m-1 ≤ I.card ∧ ∀ i ∈ I, Strong live (f i)

abbrev Endpoints (g : Game) (E : Finset (Fin g.edgeCount)) := ↥(E.image g.left)

abbrev Tuple (g : Game) (E : Finset (Fin g.edgeCount)) :=
  (Endpoints g E → Fin g.leftAlphabet) × Fin g.rightAlphabet

abbrev Atom (g : Game) (E : Finset (Fin g.edgeCount)) (L : ℕ) :=
  Endpoints g E × (Fin g.leftAlphabet → Fin (L+1)) × Fin (L+1)

def Compatible (g : Game) (E : Finset (Fin g.edgeCount)) (t : Tuple g E) : Prop :=
  ∀ e (he : e ∈ E), g.project e (t.1 ⟨g.left e,Finset.mem_image_of_mem _ he⟩) = t.2

def Carries {g : Game} {E : Finset (Fin g.edgeCount)} {L : ℕ} (t : Tuple g E) (a : Atom g E L) : Prop :=
  a.2.1 (t.1 a.1) = a.2.2

end Lax552819.PortFormulas
end

-- Lax552819.PortCatalog
section
namespace Lax552819.PortCatalog

open PortFormulas

/-- Trees of height at most the last index. This is a finite universe even though unrestricted formulas have arbitrary depth. -/
def Trees (m : ℕ) (A : Type) : ℕ → Type
  | 0 => A
  | h+1 => A ⊕ (Fin m → Trees m A h)

instance {m : ℕ} {A : Type} [Fintype A] (h : ℕ) : Fintype (Trees m A h) := by
  induction h with
  | zero => exact ‹Fintype A›
  | succ h ih => letI := ih; exact (inferInstance : Fintype (A ⊕ (Fin m → Trees m A h)))

def formula {m : ℕ} {A : Type} : (h : ℕ) → Trees m A h → Formula m A
  | 0, a => .leaf a
  | _+1, .inl a => .leaf a
  | h+1, .inr f => .gate fun i => formula h (f i)

end Lax552819.PortCatalog
end

-- Lax552819.PortEvents
section
namespace Lax552819.PortEvents

open Widths Lax185574.ConstructionWidth

abbrev Bits (m : ℕ) := Fin m → Bool

structure Connection (G : Graph) (m q : ℕ) where
  site : (Fin q ⊕ (Fin q × Bits m) ⊕ (Fin m × Fin q)) ↪ Fin G.n
  threshold : ∀ u j w, G.edges.Adj (site (.inl u)) (site (.inr (.inl (j,w)))) ↔ j ≤ u
  coordinate : ∀ j (w : Bits m) i u,
    G.edges.Adj (site (.inr (.inl (j,w)))) (site (.inr (.inr (i,u)))) ↔ w i = true

def Connection.target {G : Graph} {m q} (c : Connection G m q) (u : Fin q) := c.site (.inl u)

def Connection.input {G : Graph} {m q} (c : Connection G m q) (i : Fin m) (u : Fin q) :=
  c.site (.inr (.inr (i,u)))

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

def Feeds {G : Graph} {m q : ℕ} (A B : Signal G m q) : Prop :=
  ∀ j, ∃ c : Connection G m q, c.target = B j ∧ ∀ i, c.input i = A i

structure RawLink {G : Graph} {m q l h : ℕ} (v : RawVariable G m q l h) (b : Fin l)
    (A : Signal G m q) where
  group : Fin m → Fin q → Fin h
  injective : ∀ i, Function.Injective (A i)
  separate : ∀ i u j w, A i u ≠ v.bank b (group i j) w
  threshold : ∀ i u j w, G.edges.Adj (A i u) (v.bank b (group i j) w) ↔ j ≤ u

/-- Each child first drives a private, single-port input. The internal
connection uses all these different private inputs to drive its output. -/
inductive Realizes {G : Graph} {m q : ℕ} {A : Type} (src : A → Signal G m q) :
    Formula m A → Signal G m q → Prop
  | leaf (a : A) (B : Signal G m q) (path : Relation.ReflTransGen Feeds (src a) B) :
      Realizes src (.leaf a) B
  | gate (f : Fin m → Formula m A) (children : Fin m → Signal G m q) (pins : Fin m → Port G q)
      (B : Signal G m q) (subtree : ∀ i, Realizes src (f i) (children i))
      (paths : ∀ i, Relation.TransGen Feeds (children i) (fun _ => pins i))
      (inside : Feeds pins B) : Realizes src (.gate f) B

noncomputable def tuples (g : Game) (E : Finset (Fin g.edgeCount)) : Finset (Tuple g E) := by
  classical
  exact Finset.univ.filter (Compatible g E)

structure Wiring (G : Graph) (g : Game) (m q L : ℕ) where
  banks : ℕ
  raw : Fin g.leftSize → (Fin g.leftAlphabet → Fin (L+1)) → RawVariable G m q (L+1) banks
  source : Fin g.leftSize → (Fin g.leftAlphabet → Fin (L+1)) → Fin (L+1) → Signal G m q
  rawLink : ∀ x f b, RawLink (raw x f) b (source x f b)
  output : Signal G m q
  distinct : ∀ i, Function.Injective (output i)
  guardPath : ∀ x f b, Relation.TransGen Feeds output (fun _ => (raw x f).guard b)
  tests : ∀ y (E : Finset (Fin g.edgeCount)), E.card = m → (∀ e∈E, g.right e=y) →
    (tuples g E).Nonempty ∧ ∀ B : Trees m (Atom g E L) (tuples g E).card,
      (∀ t∈tuples g E, Strong (Carries t) (formula (tuples g E).card B)) →
      ∃ root : Signal G m q, Realizes (fun a : Atom g E L => source a.1.val a.2.1 a.2.2)
        (formula (tuples g E).card B) root ∧ Relation.TransGen Feeds root output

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

def slots : Sink S X J m l → ℕ
  | .full _ => m
  | _ => 1

def terminal : (w : Sink S X J m l) → Fin (slots w) → Name S X J E m l d
  | .full s,i => .full s i
  | .pin j b,_ => .pin j b
  | .guard x b,_ => .guard x b

include hm in
theorem slots_le (w : Sink S X J m l) : slots w ≤ m := by cases w <;> first | exact le_rfl | exact hm

theorem terminal_inj (w : Sink S X J m l) : Function.Injective (terminal (E:=E) d w) := by
  cases w <;> first | (intro i j eq;exact (Name.full.inj eq).2) | (change Function.Injective (fun _ : Fin 1 => _);exact fun _ _ _ => Subsingleton.elim _ _)

theorem terminal_ne (w : Sink S X J m l) (e : E) (u : Fin m) (j : Fin (slots w)) : Name.relay e (Fin.last d) u ≠ terminal d w j := by
  cases w <;> simp [terminal]

def net (hm : 0<m) (d : ℕ) : Net (Name S X J E m l d) X (Link E J d) m l where
  arity
    | .leave e => slots (p.stop e)
    | _ => m
  bound e := by cases e <;> first | exact le_rfl | exact slots_le hm _
  input
    | .enter e => .full (p.start e)
    | .next e t => .relay e t.castSucc
    | .leave e => .relay e (Fin.last d)
    | .formula j => .pin j
  target
    | .enter e => .relay e 0
    | .next e t => .relay e t.succ
    | .leave e => terminal d (p.stop e)
    | .formula j => .full (p.formulaOut j)
  inputInj e := by cases e <;> intro i j eq <;> simpa using eq
  targetInj e := by
    cases e with
    | leave e => exact terminal_inj d _
    | enter | next | formula =>
      intro i j eq
      simpa using eq
  disjoint e := by
    cases e with
    | enter | formula => intro _ _ h;cases h
    | next e t =>
      intro i j eq
      have bad := (Name.relay.inj eq).2.1
      have := congrArg Fin.val bad
      simp at this
    | leave e => exact terminal_ne d _ _
  source x b := .full (p.rawOut x b)
  guard x b := .guard x b
  sourceInj _ _ := by intro i j eq;simpa using eq
  guardInj _ := by intro i j eq;simpa using eq
  separate := by intro _ _ _ _ h;cases h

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

def Nodes : (h : ℕ) → Trees m A h → Type
  | 0,_ => Unit
  | _+1,.inl _ => Unit
  | h+1,.inr f => Option ((i : Fin m) × Nodes h (f i))

instance (h : ℕ) (f : Trees m A h) : Fintype (Nodes h f) := by
  induction h with
  | zero => exact (inferInstance : Fintype Unit)
  | succ h ih => cases f with
    | inl a => exact (inferInstance : Fintype Unit)
    | inr f =>
      letI (i : Fin m) := ih (f i)
      exact (inferInstance : Fintype (Option ((i : Fin m) × Nodes h (f i))))

def root : (h : ℕ) → (f : Trees m A h) → Nodes h f
  | 0,_ => ()
  | _+1,.inl _ => ()
  | _+1,.inr _ => none

inductive Op (m : ℕ) (A V : Type)
  | atom (a : A)
  | node (child : Fin m→V)
  deriving DecidableEq

def Op.rename {A' V' V : Type} (g : A→A') (j : V→V') : Op m A V→Op m A' V'
  | .atom a => .atom (g a)
  | .node f => .node (j ∘ f)

def op : (h : ℕ) → (f : Trees m A h) → Nodes h f → Op m A (Nodes h f)
  | 0,a,_ => .atom a
  | _+1,.inl a,_ => .atom a
  | h+1,.inr f,none => .node fun i => some ⟨i,root h (f i)⟩
  | h+1,.inr f,some ⟨i,t⟩ => (op h (f i) t).rename id (fun v=>some ⟨i,v⟩)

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

def start (c : Program X m l v f) (ix : Atom X l ≃ Fin n) : Wire c n → SignalName X l v f n
  | .raw a => .raw a
  | .copy a i => .copy a i.castSucc
  | .leaf ⟨(j,a),_⟩ => .copy a j.castSucc
  | .child j i => .expr (j.val.2 i)
  | .prev i => .collect i.castSucc
  | .term i => .expr (c.root i)
  | .last => .collect (Fin.last f)
  | .distribute => .output
  | .next i => .send i.castSucc
  | .entry a => .send (ix a).castSucc
  | .guard a => .entry a

def plan (c : Program X m l v f) (ix : Atom X l ≃ Fin n) : Plan (SignalName X l v f n) X (Gate c) (Wire c n) m l where
  start := start c ix
  stop
    | .raw a => .full (.copy a 0)
    | .copy a i => .full (.copy a i.succ)
    | .leaf j => .full (.expr j.val.1)
    | .child j i => .pin j i
    | .prev i | .term i => .full (.collect i.succ)
    | .last => .full .output
    | .distribute => .full (.send 0)
    | .next i => .full (.send i.succ)
    | .entry a => .full (.entry a)
    | .guard (x,b) => .guard x b
  formulaOut j := .expr j.val.1
  rawOut x b := .raw (x,b)

variable (c : Program X m l v f) (ix : Atom X l≃Fin n) (hm : 0<m) (d : ℕ)

abbrev V (c : Program X m l v f) (n d q : ℕ) := PortPaths.V (S:=SignalName X l v f n) (X:=X) (J:=Gate c) (E:=Wire c n) (m:=m) (l:=l) (q:=q) d

variable (num : V c n d q ≃ Fin N)

end Lax552819.PortProgram
end

-- Lax552819.PortAssembly
section
set_option synthInstance.maxSize 1024

namespace Lax552819.PortAssembly

open Widths ProjectionGames PortFormulas PortCatalog PortCircuit PortPhysical PortTrees PortProgram

abbrev Var (g : Game) (L : ℕ) := Fin g.leftSize × (Fin g.leftAlphabet→Fin (L+1))

abbrev Global (g : Game) (L : ℕ) := PortProgram.Atom (Var g L) (L+1)

abbrev Test (g : Game) (m : ℕ) := {u : Fin g.rightSize × Finset (Fin g.edgeCount) //
    u.2.card=m ∧ ∀e∈u.2,g.right e=u.1}

noncomputable def height {g : Game} {m : ℕ} (t : Test g m) := (tuples g t.val.2).card

abbrev TreeAt (g : Game) (m L : ℕ) (t : Test g m) := Trees m (PortFormulas.Atom g t.val.2 L) (height t)

abbrev Retained (g : Game) (m L : ℕ) (t : Test g m) := {F : TreeAt g m L t //
    ∀u∈tuples g t.val.2,Strong (Carries u) (formula (height t) F)}

abbrev Root (g : Game) (m L : ℕ) := (t : Test g m) × Retained g m L t

abbrev Site (g : Game) (m L : ℕ) := (i : Root g m L) × Nodes (height i.1) i.2.val

noncomputable instance finiteTest (g : Game) (m : ℕ) : Fintype (Test g m) := by classical exact Fintype.ofFinite _

noncomputable instance finiteKeep (g : Game) (m L : ℕ) (t : Test g m) : Fintype (Retained g m L t) := by
  classical
  exact Fintype.ofFinite _

noncomputable abbrev nroot (g : Game) (m L : ℕ) := Fintype.card (Root g m L)

noncomputable abbrev nsite (g : Game) (m L : ℕ) := Fintype.card (Site g m L)

noncomputable abbrev natom (g : Game) (L : ℕ) := Fintype.card (Global g L)

def atom {g : Game} {m L : ℕ} {t : Test g m} (z : PortFormulas.Atom g t.val.2 L) : Global g L :=
  ((z.1.val,z.2.1),z.2.2)

structure Order (g : Game) (m L : ℕ) where
  roots : Root g m L ≃ Fin (nroot g m L)
  sites : Site g m L ≃ Fin (nsite g m L)
  atoms : Global g L ≃ Fin (natom g L)

variable {g : Game} {m L : ℕ} (o : Order g m L)

noncomputable def program : Program (Var g L) m (L+1) (nsite g m L) (nroot g m L) where
  op j :=
    let t := (o.sites).symm j
    (PortTrees.op (height t.1.1) t.1.2.val t.2).rename (atom (t:=t.1.1)) (fun v=>o.sites ⟨t.1,v⟩)
  root j :=
    let t := (o.roots).symm j
    o.sites ⟨t,PortTrees.root (height t.1) t.2.val⟩

variable (hm : 0<m) (d q : ℕ)

abbrev Vertices := PortProgram.V (program o) (natom g L) d q

variable {N : ℕ} (num : Vertices o d q ≃ Fin N)

noncomputable def output := graph (PortPaths.net (plan (program o) o.atoms) hm d) num

def Possible (g : Game) (m : ℕ) : Prop := ∀ t : Test g m,(tuples g t.val.2).Nonempty

axiom wired (possible : Possible g m) : Nonempty (Wiring (output o hm d q num) g m q L)

end Lax552819.PortAssembly
end
