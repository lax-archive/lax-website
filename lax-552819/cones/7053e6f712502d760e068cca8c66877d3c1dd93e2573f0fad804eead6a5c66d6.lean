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

/-- Two vertex sets are homogeneous in `G`: either every pair of vertices
across them is adjacent, or none is. -/
def Homogeneous {V : Type} (G : SimpleGraph V) (A B : Finset V) : Prop :=
  (∀ a ∈ A, ∀ b ∈ B, G.Adj a b) ∨ (∀ a ∈ A, ∀ b ∈ B, ¬ G.Adj a b)

/-- The red degree of a part `A` in a family of parts `P`: the number of
other parts of `P` that are not homogeneous with `A`. -/
noncomputable def redDegree {V : Type} (G : SimpleGraph V)
    (P : Finset (Finset V)) (A : Finset V) : ℕ :=
  {B | B ∈ P ∧ B ≠ A ∧ ¬ Homogeneous G A B}.ncard

/-- The partition of a finite vertex type into singletons. -/
def singletonPartition (V : Type) [Fintype V] [DecidableEq V] :
    Finset (Finset V) :=
  Finset.univ.image fun v : V => ({v} : Finset V)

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

abbrev LeftLabels (g : Game) := Fin g.leftSize → Fin g.leftAlphabet

abbrev RightLabels (g : Game) := Fin g.rightSize → Fin g.rightAlphabet

def Game.wins (g : Game) (a : LeftLabels g) (b : RightLabels g) (e : Fin g.edgeCount) : Prop :=
  g.project e (a (g.left e)) = b (g.right e)

def Perfect (g : Game) : Prop := ∃ a b, ∀ e, g.wins a b e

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

end Lax552819.PortEvents
end

-- Lax552819.PortCircuit
section
namespace Lax552819.PortCircuit

open Widths ProjectionGames PortEvents PortFormulas PortCatalog

noncomputable def tuples (g : Game) (E : Finset (Fin g.edgeCount)) : Finset (Tuple g E) := by
  classical
  exact Finset.univ.filter (Compatible g E)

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

end Lax552819.PortAssembly
end

-- Lax552819.GridCounting
section
namespace Lax552819
end Lax552819
end

-- Lax552819.GridReduction
section
namespace Lax552819.GridReduction
end Lax552819.GridReduction
end

-- Lax552819.ContractionStages
section
namespace Lax552819.ContractionStages

open Lax228581.TwinWidth

abbrev Blocks (V : Type) := Finset (Finset V)

def Step {V : Type} [DecidableEq V] (G : SimpleGraph V) (d : ℕ) (S T : Blocks V) : Prop :=
  (∃ A ∈ S, ∃ B ∈ S, A ≠ B ∧ T = insert (A ∪ B) ((S.erase A).erase B)) ∧
    ∀ A ∈ T, redDegree G T A ≤ d

variable {V : Type} [Fintype V] [DecidableEq V]

end Lax552819.ContractionStages
end

-- Lax552819.TupleCycles
section
namespace Lax552819.TupleCycles

abbrev Tuple (K : ℕ) := Fin 8 → Fin K

end Lax552819.TupleCycles
end

-- Lax552819.GridReadout
section
namespace Lax552819.GridReadout
end Lax552819.GridReadout
end

-- Lax552819.GridTime
section
namespace Lax552819.GridTime
end Lax552819.GridTime
end

-- Lax552819.GridCircuit
section
namespace Lax552819.GridCircuit

open Widths GridTime GridReadout GridReduction Lax228581.TwinWidth

structure Formula (n m : ℕ) where
  variableAt : Fin m → Fin 3 → Fin n
  sign : Fin m → Fin 3 → Bool

end Lax552819.GridCircuit
end

-- Lax552819.GridPhysical
section
namespace Lax552819.GridPhysical

open Widths GridCircuit TupleCycles

/-- The adjacency table only reads these functions. Code separation and
injectivity enter in the proofs about the resulting graph. -/
structure Tables (k p q : ℕ) where
  full : Fin q → Fin (4*k) → Bool
  partialCode : Fin p → Fin (4*k) → Bool
  triple : Fin q → Fin 3 → Fin p
  order : Fin ((4*k)^8) ≃ Tuple (4*k)

end Lax552819.GridPhysical
end

-- Lax552819.GridStrips
section
namespace Lax552819.GridStrips

open GridPhysical GridCircuit ContractionStages

def bag {U X : Type} [Fintype U] [DecidableEq X] (c : U → X) (v : U) := Finset.univ.filter (fun w => c w=c v)

def parts {U X : Type} [Fintype U] [DecidableEq U] [DecidableEq X] (c : U → X) := Finset.univ.image (bag c)

variable {H q n m k p : ℕ} (pH : 0<H) (hk : 0<k) (C : Tables k p q) (F : Formula n m)

end Lax552819.GridStrips
end

-- Lax552819.BankNetwork
section
namespace Lax552819.BankNetwork

open PortEvents ContractionStages Lax228581.TwinWidth

open GridStrips (parts bag)

inductive Role (m : ℕ)
  | absent | uniform | source (i : Fin m) | target
  deriving DecidableEq,Fintype

variable {P F : Type} [Fintype P] [Fintype F] [DecidableEq P] [DecidableEq F] {m q : ℕ}

structure System (P F : Type) (m : ℕ) where
  size : P→ℕ
  role : F→P→Role m

inductive V (P F : Type) (m q : ℕ) (size : P→ℕ)
  | port (p : P) (u : Fin (size p))
  | bank (f : F) (j : Fin q) (w : Bits m)
  deriving DecidableEq,Fintype

inductive Key (P F : Type) (m q : ℕ) (size : P→ℕ)
  | port (p : P) (u : Option (Fin (size p)))
  | bank (f : F) (k : Bool ⊕ (Fin q × Bits m))
  deriving DecidableEq,Fintype

structure Cut (P F : Type) (m : ℕ) where
  take : P→ℕ
  group : F→ℕ
  mask : F→Bits m→Bool

variable (W : System P F m)

abbrev Vert (W : System P F m) (q : ℕ) := V P F m q W.size

def color (S : Cut P F m) : Vert W q → Key P F m q W.size
  | .port p u => .port p (if u.val<S.take p then none else some u)
  | .bank f j w => .bank f (if j.val<S.group f then .inl (S.mask f w) else .inr (j,w))

end Lax552819.BankNetwork
end

-- Lax552819.BankModel
section
namespace Lax552819.BankModel

open BankNetwork PortEvents PortPhysical ContractionStages

open GridStrips (bag parts)

inductive Place (P X : Type) (m : ℕ)
  | signal (p : P)
  | coordinate (x : X) (i : Fin m)
  | spare
  deriving Fintype,DecidableEq

inductive Family (E X : Type) (l m : ℕ)
  | ordinary (e : E) (g : Fin (groups m))
  | raw (x : X) (b : Fin l) (g : Fin (groups m))
  deriving Fintype,DecidableEq

variable {P E X : Type} {m l q N : ℕ}

def size (q : ℕ) : Place P X m→ℕ
  | .signal _ => q
  | _=>1

noncomputable def role (d : Net P X E m l) : Family E X l m → Place P X m → Role m := by
  classical
  exact fun f p => match f,p with
  | .ordinary e g,.signal u =>
    if ∃t, u=d.target e t ∧ groupOf (d.bound e) t=g then .target
    else if h : (∃t,groupOf (d.bound e) t=g) ∧ ∃i,u=d.input e i then .source h.2.choose else .absent
  | .raw x b g,.signal u =>
    if u=d.guard x b then .uniform
    else if ∃i,u=d.source x b i ∧ groupOf le_rfl i=g then .target else .absent
  | .raw x _ _,.coordinate y i => if x=y then .source i else .absent
  | _,_ => .absent

noncomputable def system (d : Net P X E m l) (q : ℕ) : System (Place P X m) (Family E X l m) m :=
  ⟨size q,role d⟩

variable (d : Net P X E m l)

abbrev Points (d : Net P X E m l) (q : ℕ) := Vert (system d q) q

noncomputable def toPhysical : Points d q→Vertex P X E m q l
  | .port (.signal p) u => .state p u
  | .port (.coordinate x i) _ => .coordinate x i
  | .port .spare _ => .spare
  | .bank (.ordinary e g) j w => .bank e g j w
  | .bank (.raw x b g) j w => .raw x b (finProdFinEquiv (g,j)) w

noncomputable def fromPhysical : Vertex P X E m q l→Points d q
  | .state p u => .port (.signal p) u
  | .coordinate x i => .port (.coordinate x i) (0 : Fin 1)
  | .spare => .port .spare (0 : Fin 1)
  | .bank e g j w => .bank (.ordinary e g) j w
  | .raw x b t w => .bank (.raw x b (finProdFinEquiv.symm t).1) (finProdFinEquiv.symm t).2 w

noncomputable def equiv : Points d q ≃ Vertex P X E m q l where
  toFun := toPhysical d
  invFun := fromPhysical d
  left_inv
    | .port (.signal _) _ => rfl
    | .port (.coordinate x i) u => congrArg (fun v : Fin 1 => (V.port (Place.coordinate x i) v : Points d q)) (Subsingleton.elim (α:=Fin 1) 0 u)
    | .port .spare u => congrArg (fun v : Fin 1 => (V.port Place.spare v : Points d q)) (Subsingleton.elim (α:=Fin 1) 0 u)
    | .bank (.ordinary _ _) _ _ => rfl
    | .bank (.raw _ _ _) _ _ => by simp [toPhysical,fromPhysical]
  right_inv
    | .state _ _ | .coordinate _ _ | .spare | .bank _ _ _ _ => rfl
    | .raw x b j w => by
      change Vertex.raw x b (finProdFinEquiv (finProdFinEquiv.symm j)) w=_
      rw [Equiv.apply_symm_apply]

variable [Fintype P] [Fintype E] [Fintype X] [DecidableEq P] [DecidableEq E] [DecidableEq X]

end Lax552819.BankModel
end

-- Lax552819.PortIncidence
section
set_option synthInstance.maxSize 2048

namespace Lax552819.PortIncidence

open PortPaths PortPhysical PortProgram PortEvents BankModel BankNetwork ContractionStages

open GridStrips (parts)

variable {S X J E : Type} [Fintype E] [Fintype J] [DecidableEq E] [DecidableEq J] [DecidableEq S] [DecidableEq X]

variable {m l d q N : ℕ} (p : Plan S X J E m l)

variable [Fintype X] [Fintype S]

abbrev Base (S X J E : Type) (m l d : ℕ) := Name S X J E m l d

abbrev Position (S X J E : Type) (m l d : ℕ) := Place (Base S X J E m l d) X m

abbrev NetworkCut (S X J E : Type) (m l d : ℕ) :=
  Cut (Position S X J E m l d) (Family (Link E J d) X l m) m

def Selected (cut : NetworkCut S X J E m l d) (pick : X→Fin l) :=
  ∀ x b g,0<cut.group (.raw x b g) → b=pick x

section Ranking

variable {P F : Type} [Fintype P] [Fintype F] [DecidableEq P] [DecidableEq F]

open Lax228581.TwinWidth

structure Times (P F : Type) (m : ℕ) where
  port : P→ℕ
  bank : F→ℕ
  mask : F→Bits m→Bool

def atTime (t : Times P F m) (q k : ℕ) : Cut P F m where
  take p := if t.port p<k then q else 0
  group f := if t.bank f<k then q else 0
  mask := t.mask

structure Ordered (W : System P F m) (t : Times P F m) (q final : ℕ) : Prop where
  size : ∀p,W.size p≤q
  target : ∀f p,W.role f p=.target → t.bank f=t.port p
  source : ∀f p i,W.role f p=.source i → t.bank f<final →
    t.port p<t.bank f ∨ ∀w z,t.mask f w=t.mask f z → w i=z i

variable {q N : ℕ}

end Ranking

end Lax552819.PortIncidence
end

-- Lax552819.PortForward
section
set_option synthInstance.maxSize 2048

namespace Lax552819.PortForward

open PortPaths PortPhysical PortProgram PortEvents BankModel BankNetwork PortIncidence ContractionStages

open GridStrips (parts)

variable {S X J E : Type} {m l d q N : ℕ} (p : Plan S X J E m l)

abbrev Site (S X J E : Type) (m l d : ℕ) := Sink S X J m l ⊕ (E×Fin (d+1))

abbrev Full (s : S) : Site S X J E m l d := .inl (.full s)

def site : Name S X J E m l d→Site S X J E m l d
  | .full s _ => Full s
  | .pin j i => .inl (.pin j i)
  | .guard x b => .inl (.guard x b)
  | .relay e t _ => .inr (e,t)

def source : Link E J d→Fin m→Site S X J E m l d
  | .enter e,_ => Full (p.start e)
  | .next e k,_ => .inr (e,k.castSucc)
  | .leave e,_ => .inr (e,Fin.last d)
  | .formula j,i => .inl (.pin j i)

def target : Link E J d→Site S X J E m l d
  | .enter e => .inr (e,0)
  | .next e k => .inr (e,k.succ)
  | .leave e => .inl (p.stop e)
  | .formula j => Full (p.formulaOut j)

variable (pick : X→Fin l)

def Allowed (z : Site S X J E m l d) := ∀x b,z=Full (p.rawOut x b) → b=pick x

def Rule (live : Site S X J E m l d→Prop) (z : Site S X J E m l d) :=
  Allowed p pick z ∧ ∀e,target p e=z → ∃ skip : Option (Fin m),∀i,skip=some i ∨ live (source p e i)

def round : ℕ→Site S X J E m l d→Prop
  | 0,_ => False
  | k+1,z => Rule p pick (round k) z

def Live (z : Site S X J E m l d) := ∃k,round p pick k z

variable [Fintype S] [Fintype X] [Fintype J] [Fintype E]

section Program

variable {v f n : ℕ} [DecidableEq X] (c : Program X m l v f) (ix : Atom X l≃Fin n)

end Program

open Lax228581.TwinWidth

variable [DecidableEq S] [DecidableEq X] [DecidableEq J] [DecidableEq E]

section Forest

open PortAssembly ProjectionGames

variable {g : Game} {m L d N : ℕ} (o : Order g m L) (hm : 0<m) (num : Vertices o d (2^m)≃Fin N)

noncomputable abbrev forestPlan := plan (program o) o.atoms

noncomputable def frontier (d : ℕ) : Finset (Site (SignalName (Var g L) (L+1) (nsite g m L) (nroot g m L) (natom g L))
    (Var g L) (Gate (program o)) (Wire (program o) (natom g L)) m (L+1) d) := by
  classical
  exact insert (Full .output) ((Finset.univ.image (fun i=>Full (.expr ((program o).root i)))) ∪
    (Finset.univ.image (fun a : Atom (Var g L) (L+1)=>Sum.inl (Sink.guard a.1 a.2))))

end Forest

end Lax552819.PortForward
end

-- Lax552819.RelayCompression
section
namespace Lax552819.RelayCompression
end Lax552819.RelayCompression
end

-- Lax552819.WireBanks
section
set_option synthInstance.maxSize 2048

namespace Lax552819.WireBanks

open PortPaths PortPhysical PortForward PortEvents PortIncidence BankNetwork BankModel ContractionStages

open RelayCompression Lax228581.TwinWidth PortAssembly ProjectionGames

variable {S X J E : Type} {m l d q N : ℕ}

variable [DecidableEq E] [DecidableEq J] [DecidableEq S] [DecidableEq X] [Fintype S] [Fintype X] [Fintype E] [Fintype J]

def enabled (wires : Finset E) : Link E J d→Bool
  | .enter e | .next e _ | .leave e=>decide (e∈wires)
  | .formula _=>false

variable {g : Game} {m L d N : ℕ} (o : Order g m L) (hm : 0<m) (num : Vertices o d (2^m)≃Fin N)

end Lax552819.WireBanks
end

-- Lax552819.PortWindows
section
set_option synthInstance.maxSize 2048

namespace Lax552819.PortWindows

open PortPaths PortPhysical PortIncidence PortEvents BankModel BankNetwork ContractionStages GridStrips WireBanks

open Lax228581.TwinWidth

variable {S X J E : Type} {m l d q : ℕ}

variable [DecidableEq E] [DecidableEq S] [DecidableEq X] [DecidableEq J]

variable [Fintype E] [Fintype J] [Fintype X] [Fintype S]

abbrev Held (E J : Type) (d : ℕ):=(E×Fin (d+1)) ⊕ Link E J d

variable (p : Plan S X J E m l) (hm : 0<m) (wires : Finset E)

def zone : Points (net p hm d) q→Option (Held E J d)
  | .port (.signal (.relay e j _)) _=>if e∈wires then some (.inl (e,j)) else none
  | .bank (.ordinary k _) ..=>if enabled wires k then some (.inr k) else none
  | _=>none

def heldLabel {V I K : Type} (owner : V→Option I) (key : V→K) (v : V) : I⊕K :=
  match owner v with
  | some i=>.inl i
  | none=>.inr (key v)

noncomputable def locked (q : ℕ) (cut : NetworkCut S X J E m l d) :=
  heldLabel (zone p hm wires) (BankNetwork.color (system (net p hm d) q) cut)

end Lax552819.PortWindows
end

-- Lax552819.SerialDelivery
section
set_option synthInstance.maxSize 2048

namespace Lax552819.SerialDelivery

open PortPaths PortPhysical PortIncidence PortForward PortEvents BankModel BankNetwork ContractionStages GridStrips

open Lax228581.TwinWidth PortAssembly ProjectionGames

variable {S X J E : Type} {m l d q N : ℕ}

variable [DecidableEq E] [DecidableEq J] [DecidableEq S] [DecidableEq X]

variable [Fintype S] [Fintype X] [Fintype E] [Fintype J]

structure Delivery (p : Plan S X J E m l) (hm : 0<m) (d q : ℕ) (pick : X→Fin l) where
  schedule : Times (Position S X J E m l d) (Family (Link E J d) X l m) m
  cutoff : ℕ
  relay : E→Fin (d+1)→ℕ
  finish : Sink S X J m l→ℕ
  ordered : Ordered (system (net p hm d) q) schedule q cutoff
  selected : Selected (atTime schedule q cutoff) pick
  coordinates : ∀x i,1 ≤ (atTime schedule q cutoff).take (.coordinate x i)
  rawTime : ∀x b g i,schedule.bank (.raw x b g)=schedule.port (.signal (.full (p.rawOut x b) i))
  liveEnd : ∀n s,site n=Sum.inl s →
    (schedule.port (.signal n)<cutoff ↔ Live (d:=d) p pick (Sum.inl s))
  atRelay : ∀e,Live (d:=d) p pick (.inl (p.stop e)) → ∀j i,schedule.port (.signal (.relay e j i))=relay e j
  atStart : ∀e,Live (d:=d) p pick (.inl (p.stop e)) → ∀i,schedule.port (.signal (.full (p.start e) i))<relay e 0
  atTerminal : ∀s,Live (d:=d) p pick (.inl s) → ∀i,schedule.port (.signal (terminal d s i))=finish s
  firstLink : ∀e,Live (d:=d) p pick (.inl (p.stop e)) → ∀g,schedule.bank (.ordinary (.enter e) g)=relay e 0
  nextLink : ∀e,Live (d:=d) p pick (.inl (p.stop e)) → ∀j:Fin d,∀g,schedule.bank (.ordinary (.next e j) g)=relay e j.succ
  atBank : ∀e,Live (d:=d) p pick (.inl (p.stop e)) → ∀g,schedule.bank (.ordinary (.leave e) g)=finish (p.stop e)
  consecutive : ∀e,∀j:Fin d,relay e j.succ=relay e j.castSucc+1
  beforeFinish : ∀e j,relay e j<finish (p.stop e)
  separated : ∀e f i j t,relay e 0≤t → t≤relay e i → relay f 0≤t → t≤relay f j → e=f
  destinations : ∀e f,p.stop e≠p.stop f → finish (p.stop e)<relay f 0 ∨ finish (p.stop f)<relay e 0

variable {g : Game} {m L d N : ℕ} (o : Order g m L) (hm : 2≤m) (num : Vertices o d (2^m)≃Fin N)

end Lax552819.SerialDelivery
end

-- Lax552819.InterleavedDelivery
section
set_option synthInstance.maxSize 2048

namespace Lax552819.InterleavedDelivery

open PortPaths PortPhysical PortIncidence PortEvents BankModel BankNetwork ContractionStages GridStrips

open Lax228581.TwinWidth PortWindows PortForward SerialDelivery

section Network

variable {S X J E : Type} {m l d q N : ℕ}

variable [DecidableEq E] [DecidableEq S] [DecidableEq X] [DecidableEq J]

variable [Fintype E] [Fintype J] [Fintype X] [Fintype S]

variable (p : Plan S X J E m l) (hm : 0<m)

noncomputable def delivered (d q : ℕ) (pick : X→Fin l) (z : Delivery p hm d q pick) (k : ℕ) : Finset E:=by
  classical
  exact Finset.univ.filter (fun e=>Live (d:=d) p pick (.inl (p.stop e)) ∧ z.finish (p.stop e)<k)

end Network

section Forest

open PortAssembly ProjectionGames PortProgram

variable {g : Game} {m L d N : ℕ} (o : Order g m L) (hm : 2≤m) (num : Vertices o d (2^m)≃Fin N)

end Forest

end Lax552819.InterleavedDelivery
end

-- Lax552819.RawRoutes
section
set_option synthInstance.maxSize 2048

namespace Lax552819.RawRoutes

open Lax552819 PortProgram PortIncidence PortPaths PortEvents BankNetwork PortForward PortPhysical BankModel ContractionStages GridStrips

open Lax552819.WireBanks

open Lax552819.SerialDelivery Lax552819.InterleavedDelivery Lax552819.PortWindows Lax228581.TwinWidth

variable {X : Type} {m l v f n d q N : ℕ}

section Intervals

variable {S X J E : Type}

variable [DecidableEq E] [DecidableEq S] [DecidableEq X] [DecidableEq J]

variable [Fintype E] [Fintype J] [Fintype X] [Fintype S]

variable (p:Plan S X J E m l) (hm:0<m) (wires:Finset E)

end Intervals

section Program

variable [Fintype X] [DecidableEq X] (c:Program X m l v f) (ix:Atom X l≃Fin n)

variable (fresh:X→Fin l)

def freshW : Finset (Wire c n):=Finset.univ.image (fun x:X=>Routes.raw (x,fresh x))

end Program

section Forest

open PortAssembly ProjectionGames

variable {g:Game} {m L d N : ℕ} (o:Order g m L) (hm:2≤m) (num:Vertices o d (2^m)≃Fin N)

end Forest

end Lax552819.RawRoutes
end

-- Lax552819.VariableEnds
section
set_option synthInstance.maxSize 2048

namespace Lax552819.VariableEnds

open Lax552819 PortProgram PortPhysical PortPaths PortForward PortEvents PortIncidence BankModel BankNetwork ContractionStages GridStrips

open Lax552819.PortWindows Lax552819.WireBanks Lax228581.TwinWidth

open Lax552819.SerialDelivery Lax552819.RawRoutes Lax552819.InterleavedDelivery

section Network

variable {X : Type} {m l v f n d q N:ℕ}

variable [Fintype X] [DecidableEq X]

variable (c:Program X m l v f) (ix:Atom X l≃Fin n) (hm:0<m)

abbrev NName (c:Program X m l v f) (n d:ℕ) := Name (SignalName X l v f n) X (Gate c) (Wire c n) m l d

def portOwner : NName c n d→Option (Atom X l×Bool)
  | .full (.raw a) _=>some (a,false)
  | .full (.entry a) _=>some (a,true)
  | _=>none

abbrev BaseKey (c:Program X m l v f) (ix:Atom X l≃Fin n) (hm:0<m) (d q:ℕ):=
  Key (Position (SignalName X l v f n) X (Gate c) (Wire c n) m l d) (Family (Link (Wire c n) (Gate c) d) X l m) m q (system (net (plan c ix) hm d) q).size

abbrev Palette (c:Program X m l v f) (ix:Atom X l≃Fin n) (hm:0<m) (d q:ℕ):=
  Held (Wire c n) (Gate c) d ⊕ BaseKey c ix hm d q

def localColor (pick:X→Fin l) : Palette c ix hm d q→Option (Atom X l×Bool)
  | .inr (.port (.signal s) _)=>(portOwner c s).bind (fun a=>if a.1.2=pick a.1.1 then some a else none)
  | _=>none

abbrev Key₂ (c:Program X m l v f) (ix:Atom X l≃Fin n) (hm:0<m) (d q:ℕ):=(Atom X l×Bool) ⊕ Palette c ix hm d q

def rawOf (pick:X→Fin l) : Key₂ c ix hm d q→Option (Atom X l)
  | .inr (.inr (.bank (.raw x b _) _))=>if b=pick x then some (x,b) else none
  | _=>none

noncomputable def complete (A:NetworkCut (SignalName X l v f n) X (Gate c) (Wire c n) m l d) (past:Finset (Wire c n)) (pick:X→Fin l) :=
  heldLabel (rawOf (d:=d) (q:=q) c ix hm pick) id ∘ heldLabel (localColor c ix hm pick) id ∘ locked (plan c ix) hm past q A

end Network

section Forest

open PortAssembly ProjectionGames

variable {g:Game} {m L d N : ℕ} (o:Order g m L) (hm:2≤m) (num:Vertices o d (2^m)≃Fin N)

end Forest

end Lax552819.VariableEnds
end

-- Lax552819.VariableHubs
section
set_option synthInstance.maxSize 2048

namespace Lax552819.VariableHubs

open Lax552819 PortProgram PortPhysical PortPaths PortForward PortEvents PortIncidence BankModel BankNetwork ContractionStages GridStrips

open Lax552819.PortWindows Lax552819.WireBanks Lax552819.VariableEnds Lax228581.TwinWidth

section Network

variable {X : Type} {m l v f n d q N:ℕ}

variable [Fintype X] [DecidableEq X]

variable (c:Program X m l v f) (ix:Atom X l≃Fin n) (hm:0<m)

abbrev K (c:Program X m l v f) (ix:Atom X l≃Fin n) (hm:0<m) (d q:ℕ):=Atom X l⊕Key₂ c ix hm d q

def hub (pick:X→Fin l) : K c ix hm d q→Option X
  | .inl a | .inr (.inl (a,false))=>if a.2=pick a.1 then some a.1 else none
  | .inr (.inr (.inr (.port (.signal (.guard x b)) _)))=>if b=pick x then some x else none
  | _=>none

noncomputable def combined (A:NetworkCut (SignalName X l v f n) X (Gate c) (Wire c n) m l d)
    (kept:Finset (Wire c n)) (fresh:X→Fin l) :=
  heldLabel (hub (d:=d) (q:=q) c ix hm fresh) id ∘ VariableEnds.complete c ix hm A kept fresh

open SerialDelivery InterleavedDelivery RawRoutes

noncomputable def Settled (num:PortProgram.V c n d q≃Fin N) (old:X→Fin l) : Prop:=by
  classical
  let p:=plan c ix
  exact ∃z:Delivery p hm d q old,∀fresh:X→Fin l,
    ∃A:NetworkCut (SignalName X l v f n) X (Gate c) (Wire c n) m l d,
    let start:=atTime z.schedule q z.cutoff
    let kept:=delivered p hm d q old z z.cutoff∪freshW c fresh
    (∀s,start.take s≤A.take s) ∧ (∀f,start.group f≤A.group f) ∧
    (∀x i,A.take (.signal (.full (.copy (x,fresh x) 0) i))=q) ∧
    (∀x g,A.group (.raw x (fresh x) g)=q) ∧
    Relation.ReflTransGen (Step ((PortPhysical.graph (net p hm d) num).edges.comap ((equiv (net p hm d)).trans num)) (m+88))
      (singletonPartition _) (parts (combined c ix hm A kept fresh))

end Network

section Forest

open PortAssembly ProjectionGames

variable {g:Game} {m L d N : ℕ} (o:Order g m L) (hm:2≤m) (num:Vertices o d (2^m)≃Fin N)

axiom perfect (yes:Perfect g) : ∃pick:Var g L→Fin (L+1),
    Settled (program o) o.atoms (by omega) num pick ∧ ∀u∈frontier o d,Live (forestPlan o) pick u

end Forest

end Lax552819.VariableHubs
end
