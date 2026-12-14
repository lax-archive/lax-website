-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Lean.Elab.Deriving.Basic
import Lean.Elab.Deriving.Util
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Connectivity.Connected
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

/-- A partition sequence of `G` in which every part has red degree at most
`d`: starting from the singleton partition, each step merges two parts into
one, until a single part remains. -/
structure PartitionSequence {V : Type} [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) (d : ℕ) where
  /-- The number of merge steps. -/
  stepCount : ℕ
  /-- The partition after each number of merge steps. -/
  partition : ℕ → Finset (Finset V)
  /-- The sequence starts at the singleton partition. -/
  starts : partition 0 = singletonPartition V
  /-- The sequence ends with a single part. -/
  ends : (partition stepCount).card ≤ 1
  /-- Each step merges two distinct parts into one and keeps all other
  parts. -/
  step_merges :
    ∀ i, i < stepCount → ∃ A ∈ partition i, ∃ B ∈ partition i, A ≠ B ∧
      partition (i + 1) = insert (A ∪ B) (((partition i).erase A).erase B)
  /-- Every part of every partition in the sequence has red degree at most
  `d`. -/
  redDegree_le :
    ∀ i, i ≤ stepCount → ∀ ⦃A⦄, A ∈ partition i →
      redDegree G (partition i) A ≤ d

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

/-- The red graph on the blocks of the indicated partition. -/
def redGraph {G : Graph} (P : Finset (Finset (Fin G.n))) : SimpleGraph (Finset (Fin G.n)) :=
  SimpleGraph.fromRel (fun A B => A ∈ P ∧ B ∈ P ∧ ¬Homogeneous G.edges A B)

def RedBallBound {G : Graph} {d : ℕ} (s : PartitionSequence G.edges d) (r B : ℕ) : Prop :=
  ∀ i ≤ s.stepCount, ∀ A ∈ s.partition i,
    {K | ∃ w : (redGraph (G := G) (s.partition i)).Walk A K, w.length ≤ r}.ncard ≤ B

end Lax552819.Widths
end

-- Lax552819.Algorithms
section
namespace Lax552819.Algorithms
end Lax552819.Algorithms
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

-- Lax552819.RoutedPaths
section
namespace Lax552819.RoutedPaths
end Lax552819.RoutedPaths
end

-- Lax552819.BandwidthPaths
section
namespace Lax552819.BandwidthPaths
end Lax552819.BandwidthPaths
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

-- Lax552819.Directory
section
namespace Lax552819.Directory

variable {N : ℕ}

def atRank (s : Finset (Fin N)) := s.orderIsoOfFin rfl

end Lax552819.Directory
end

-- Lax552819.LocalTests
section
namespace Lax552819.LocalTests
end Lax552819.LocalTests
end

-- Lax552819.PortConstruction
section
namespace Lax552819.PortConstruction

open Widths Algorithms ProjectionGames Lax434930.PolynomialTime

def labelBound (m : ℕ) : ℕ := m*(2^(m-2)+1)

/-- Distinct binary vectors are adjacent when their dot product is 1. -/
abbrev BinarySpace (n : ℕ) := Fin n → ZMod 2

noncomputable def numberVectors (n : ℕ) : BinarySpace n ≃ Fin (2^n) :=
  Fintype.equivFinOfCardEq (by simp [BinarySpace, ZMod.card])

def dot {n : ℕ} (x y : BinarySpace n) := ∑ i, x i * y i

noncomputable def dotGraph (n : ℕ) : Graph where
  n := 2^n
  nonempty := Nat.two_pow_pos _
  edges := {
    Adj x y := x ≠ y ∧ dot ((numberVectors n).symm x) ((numberVectors n).symm y) = 1
    symm := ⟨fun _ _ h => ⟨h.1.symm, by simpa only [dot, mul_comm] using h.2⟩⟩
    loopless := ⟨fun _ h => h.1 rfl⟩ }

end Lax552819.PortConstruction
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

noncomputable def output := graph (PortPaths.net (plan (program o) o.atoms) hm d) num

def Possible (g : Game) (m : ℕ) : Prop := ∀ t : Test g m,(tuples g t.val.2).Nonempty

end Lax552819.PortAssembly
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

variable (W : System P F m)

abbrev Vert (W : System P F m) (q : ℕ) := V P F m q W.size

def reads (role : Role m) (j u : ℕ) (w : Bits m) : Prop :=
  match role with
  | .absent => False
  | .uniform => True
  | .source i => w i=true
  | .target => j≤u

def rel : Vert W q→Vert W q→Prop
  | .bank f j w,.port p u => reads (W.role f p) j.val u.val w
  | _,_ => False

def graph (q : ℕ) := SimpleGraph.fromRel (rel (q:=q) W)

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

variable [Fintype P] [Fintype E] [Fintype X] [DecidableEq P] [DecidableEq E] [DecidableEq X]

end Lax552819.BankModel
end

-- Lax552819.PortIncidence
section
namespace Lax552819.PortIncidence
end Lax552819.PortIncidence
end

-- Lax552819.PortForward
section
namespace Lax552819.PortForward
end Lax552819.PortForward
end

-- Lax552819.PortCoarse
section
namespace Lax552819.PortCoarse
end Lax552819.PortCoarse
end

-- Lax552819.PortSchedules
section
set_option synthInstance.maxSize 1024

namespace Lax552819.PortSchedules

open Widths ProjectionGames PortAssembly PortConstruction Lax434930.PolynomialTime Algorithms

structure Layout (g : Game) (m : ℕ) where
  order : Order g m (labelBound m)
  length : ℕ
  count : ℕ
  numbering : Vertices order length (2^m) ≃ Fin count

noncomputable def negative (m : ℕ) := dotGraph (m+1)

noncomputable def output {g : Game} {m : ℕ} (hm : 3≤m) (s : Layout g m) : Graph := by
  classical
  exact if Possible g m then PortAssembly.output s.order (by omega) s.length (2^m) s.numbering else negative m

end Lax552819.PortSchedules
end

-- Lax552819.PortSize
section
set_option synthInstance.maxSize 1024

namespace Lax552819.PortSize

open ProjectionGames PortAssembly PortCatalog PortFormulas PortProgram PortPaths PortPhysical

variable {g : Game} {m L A : ℕ}

def trees (m u : ℕ) : ℕ→ℕ
  | 0 => u
  | h+1 => u+(trees m u h)^m

def tupleCap (m A : ℕ) := A^m*A

def labelCap (m L A : ℕ) := m*(L+1)^A*(L+1)

def treeCap (m L A : ℕ) := trees m (labelCap m L A) (tupleCap m A)

def maxSignals (a v f : ℕ) := a+a*(v+1)+v+(f+1)+1+(a+1)+a

end Lax552819.PortSize
end

-- Lax552819.PortCore
section
set_option synthInstance.maxSize 2048

namespace Lax552819.PortCore

open PortPaths PortProgram PortPhysical PortForward PortCoarse ContractionStages GridStrips Lax228581.TwinWidth

variable {S X : Type} {m l d q N : ℕ}

variable {v f n : ℕ}

variable [Fintype X] [DecidableEq X]

variable (c : Program X m l v f) (ix : Atom X l≃Fin n) (hm : 0<m)

open ProjectionGames PortAssembly PortConstruction

variable {g : Game}

def relayCount (m A r left right edges : ℕ) :=
  let L:=labelBound m
  let x:=left*(L+1)^A
  let f:=right*edges^m*PortSize.treeCap m L A
  let v:=f*(m+1)^PortSize.tupleCap m A
  (x+PortSize.maxSignals (x*(L+1)) v f+1)*(3*(L+1)+m+2)+8*r+10

end Lax552819.PortCore
end

-- Lax552819.PortRead
section
namespace Lax552819.PortRead
end Lax552819.PortRead
end

-- Lax552819.PortIndex
section
namespace Lax552819.PortIndex

open Lax552819.Directory Lax552819.PortRead Lax552819.PortAssembly Lax552819.ProjectionGames

open Lax552819.Algorithms Lax434930.PolynomialTime Lax429075.Encoding

def digits (g : Game) (m : ℕ) (k : Fin (g.edgeCount^m)) : Fin m→Fin g.edgeCount:=finFunctionFinEquiv.symm k

noncomputable def slots (g : Game) (m : ℕ) : Finset (Fin (g.edgeCount^m)) := by
  classical
  exact Finset.univ.filter fun k=>StrictMono (digits g m k) ∧ ∀i j,g.right (digits g m k i)=g.right (digits g m k j)

noncomputable def codes (g : Game) (m : ℕ) (hm : 0<m) : Test g m≃↥(slots g m) := by
  classical
  let row (t : Test g m) := t.val.2.orderEmbOfFin t.property.1
  have mem (t : Test g m) (i : Fin m):row t i∈t.val.2:=(t.val.2.orderIsoOfFin t.property.1 i).property
  let code (t : Test g m) : slots g m := ⟨finFunctionFinEquiv (row t),by
    change finFunctionFinEquiv (row t)∈slots g m
    apply Finset.mem_filter.mpr
    refine ⟨Finset.mem_univ _,?_⟩
    simp only [digits,Equiv.symm_apply_apply]
    exact ⟨(row t).strictMono,fun i j=>(t.property.2 _ (mem t i)).trans (t.property.2 _ (mem t j)).symm⟩⟩
  have sorted (k : slots g m) : StrictMono (digits g m k.val) ∧ ∀i j,g.right (digits g m k.val i)=g.right (digits g m k.val j) :=
    (Finset.mem_filter.mp k.property).2
  let z : Fin m:=⟨0,hm⟩
  let decode (k : slots g m) : Test g m:=
    ⟨(g.right (digits g m k.val z),Finset.univ.image (digits g m k.val)),by
      simp [Finset.card_image_of_injective _ (sorted k).1.injective],by
      intro e he;obtain ⟨i,_,rfl⟩:=Finset.mem_image.mp he;exact (sorted k).2 i z⟩
  refine ⟨code,decode,?_,?_⟩
  · intro t;apply Subtype.ext;apply Prod.ext
    · simpa [decode,code,digits] using t.property.2 _ (mem t z)
    · simpa [decode,code,digits,row] using Finset.image_orderEmbOfFin_univ t.val.2 t.property.1
  · intro k;apply Subtype.ext
    apply finFunctionFinEquiv.symm.injective
    change finFunctionFinEquiv.symm (finFunctionFinEquiv (row (decode k)))=digits g m k.val
    rw [Equiv.symm_apply_apply]
    exact (Finset.orderEmbOfFin_unique (decode k).property.1 (fun i=>Finset.mem_image_of_mem _ (Finset.mem_univ i)) (sorted k).1).symm

noncomputable def order (g : Game) (m : ℕ) (hm : 0<m) :=
  (codes g m hm).trans ((atRank (slots g m)).toEquiv.symm)

end Lax552819.PortIndex
end

-- Lax552819.PortLocal
section
namespace Lax552819.PortLocal

open Lax552819.PortFormulas Lax552819.ProjectionGames Lax552819.PortAssembly PortCircuit PortCatalog PortTrees

set_option synthInstance.maxSize 2048

structure Shape (m A : ℕ) where
  vertices : Fin (m+1)
  leftA : Fin (A+1)
  rightA : Fin (A+1)
  owner : Fin m→Fin vertices.val
  label : Fin m→Fin leftA.val→Fin rightA.val
  deriving DecidableEq,Fintype

variable {g : Game} {m L A : ℕ}

noncomputable def row (t : Test g m) := t.val.2.orderEmbOfFin t.property.1

noncomputable abbrev ends (t : Test g m) := t.val.2.image g.left

noncomputable abbrev here (t : Test g m) (i : Fin m) : (ends t) :=
  ⟨g.left (row t i),Finset.mem_image_of_mem _ ((t.val.2.orderIsoOfFin t.property.1 i).property)⟩

noncomputable def describe (t : Test g m) (hl : g.leftAlphabet≤A) (hr : g.rightAlphabet≤A) : Shape m A where
  vertices:=⟨(ends t).card,by have h:=Finset.card_image_le (s:=t.val.2) (f:=g.left);exact Nat.lt_succ_of_le (h.trans_eq t.property.1)⟩
  leftA:=⟨g.leftAlphabet,by omega⟩
  rightA:=⟨g.rightAlphabet,by omega⟩
  owner i:=((ends t).orderIsoOfFin rfl).symm (here t i)
  label i a:=g.project (row t i) a

abbrev Answers (s : Shape m A) := (Fin s.vertices.val→Fin s.leftA.val) × Fin s.rightA.val

abbrev Literal (s : Shape m A) (L : ℕ) := Fin s.vertices.val × (Fin s.leftA.val→Fin (L+1)) × Fin (L+1)

def consistent (s : Shape m A) (ans : Answers s) := ∀i,s.label i (ans.1 (s.owner i))=ans.2

noncomputable def solutions (s : Shape m A) : Finset (Answers s) := by classical exact Finset.univ.filter (consistent s)

def holds (s : Shape m A) {L : ℕ} (a : Answers s) (z : Literal s L) := z.2.1 (a.1 z.1)=z.2.2

abbrev Forest (s : Shape m A) (L : ℕ) :=
  {F : Trees m (Literal s L) (solutions s).card // ∀a∈solutions s,Strong (holds s a) (formula (solutions s).card F)}

variable (t : Test g m) (hl : g.leftAlphabet≤A) (hr : g.rightAlphabet≤A)

noncomputable def atomEquiv (L : ℕ) : PortFormulas.Atom g t.val.2 L ≃ Literal (describe t hl hr) L :=
  (((ends t).orderIsoOfFin rfl).toEquiv.symm).prodCongr (Equiv.refl _)

abbrev LocalForest (s : Shape m A) (L k : ℕ) :=
  {F : Trees m (Literal s L) k // ∀a∈solutions s,Strong (holds s a) (formula k F)}

structure Book (t : Test g m) (s : Shape m A) (L k : ℕ) (e : PortFormulas.Atom g t.val.2 L≃Literal s L) where
  tree : Retained g m L t≃LocalForest s L k
  node : ∀i : Retained g m L t,Nodes (height t) i.val≃Nodes k (tree i).val
  rootMap : ∀i,node i (root (height t) i.val)=root k (tree i).val
  instruction : ∀i j,op k (tree i).val (node i j)=(op (height t) i.val j).rename e (node i)

abbrev LocalSites (s : Shape m A) (L : ℕ) := (i : Forest s L)×Nodes (solutions s).card i.val

abbrev SitesAt (g : Game) (m L : ℕ) (t : Test g m) := (i : Retained g m L t)×Nodes (height t) i.val

noncomputable instance forestFinite (s : Shape m A) (L : ℕ) : Fintype (Forest s L) := by classical exact Fintype.ofFinite _

noncomputable instance keptFinite (L : ℕ) : Fintype (Retained g m L t) := PortAssembly.finiteKeep g m L t

end Lax552819.PortLocal
end

-- Lax552819.ForestOrder
section
set_option synthInstance.maxSize 2048

namespace Lax552819.ForestOrder

open PortIndex PortLocal PortAssembly ProjectionGames Directory

variable {U T : Type} {B : T→Type}

def pairTag (which : U→T) (B : T→Type) :
    ((u : U)×B (which u))≃{a : U×((t : T)×B t) // which a.1=a.2.1} where
  toFun | ⟨u,b⟩=>⟨(u,⟨which u,b⟩),rfl⟩
  invFun | ⟨(u,⟨t,b⟩),eq⟩=>⟨u,eq.symm ▸ b⟩
  left_inv | ⟨u,b⟩=>rfl
  right_inv | ⟨(u,⟨t,b⟩),eq⟩=>by change which u=t at eq; subst t; rfl

variable {S C : Type} [Fintype C] [DecidableEq S]

noncomputable def pairCode (n : ℕ) (C : Type) [Fintype C] : Fin n × C≃Fin (n*Fintype.card C) :=
  (Equiv.prodCongr (Equiv.refl _) (Fintype.equivFin _)).trans finProdFinEquiv

noncomputable def denseSet {n : ℕ} (shape : Fin n→S) (mark : C→S) : Finset (Fin (n*Fintype.card C)) :=
  Finset.univ.filter (fun j=>let u:=(pairCode n C).symm j;shape u.1=mark u.2)

noncomputable def packed {n : ℕ} (shape : Fin n→S) (mark : C→S) :
    {a : Fin n×C // shape a.1=mark a.2}≃Fin (denseSet shape mark).card :=
  (Equiv.subtypeEquiv (pairCode n C) (q:=fun j=>j∈denseSet shape mark) (fun a=>by simp [denseSet])).trans
    (atRank (denseSet shape mark)).toEquiv.symm

class Catalogues (m A : ℕ) where
  get {g : Game} (hl : g.leftAlphabet≤A) (hr : g.rightAlphabet≤A) (t : Test g m) (L : ℕ) :
    Book t (describe t hl hr) L (solutions (describe t hl hr)).card (atomEquiv t hl hr L)

variable {g : Game} {m A L : ℕ} [Catalogues m A] (hm : 0<m) (hl : g.leftAlphabet≤A) (hr : g.rightAlphabet≤A)

abbrev RootTag (m A L : ℕ) := (s : Shape m A)×Forest s L

abbrev NodeTag (m A L : ℕ) := (s : Shape m A)×LocalSites s L

noncomputable def testShape (i : Fin (slots g m).card) := describe ((order g m hm).symm i) hl hr

noncomputable def initialKeys (D : (t : Test g m)→Type) (B : Shape m A→Type)
    (loc : ∀t,D t≃B (describe t hl hr)) :
    ((t : Test g m)×D t) ≃ {a : Fin (slots g m).card×((s : Shape m A)×B s) // testShape hm hl hr a.1=a.2.1} :=
  ((Equiv.sigmaCongrRight loc).trans (pairTag (fun t=>describe t hl hr) B)).trans
    (Equiv.subtypeEquiv (Equiv.prodCongr (order g m hm) (Equiv.refl _)) (fun a=>by simp [testShape]))

noncomputable def book (t : Test g m) (L : ℕ) := Catalogues.get hl hr t L

noncomputable def rootKeys (L : ℕ) := initialKeys hm hl hr (Retained g m L) (fun s=>Forest s L) (fun t=>(book hl hr t L).tree)

noncomputable def nodeKeys (L : ℕ) :=
  (Equiv.sigmaAssoc (fun t F=>PortTrees.Nodes (height t) (F : Retained g m L t).val)).trans
    (initialKeys hm hl hr (SitesAt g m L) (fun s=>LocalSites s L)
      (fun t=>Equiv.sigmaCongr (book hl hr t L).tree (book hl hr t L).node))

noncomputable def rootNumber (L : ℕ) := (rootKeys hm hl hr L).trans (packed (testShape hm hl hr) (fun z : RootTag m A L=>z.1))

noncomputable def nodeNumber (L : ℕ) := (nodeKeys hm hl hr L).trans (packed (testShape hm hl hr) (fun z : NodeTag m A L=>z.1))

noncomputable def atomNumber {g : Game} (L : ℕ) : Global g L ≃ Fin (natom g L) :=
  let var := (Equiv.prodCongr (Equiv.refl (Fin g.leftSize)) (finFunctionFinEquiv (m:=L+1) (n:=g.leftAlphabet))).trans finProdFinEquiv
  ((Equiv.prodCongr var (Equiv.refl (Fin (L+1)))).trans finProdFinEquiv).trans (finCongr (by simp [natom,Global,PortProgram.Atom,Var]))

noncomputable def assemblyOrder (L : ℕ) : Order g m L where
  roots := (rootNumber hm hl hr L).trans (finCongr (by simpa using (Fintype.card_congr (rootNumber hm hl hr L)).symm))
  sites := (nodeNumber hm hl hr L).trans (finCongr (by simpa using (Fintype.card_congr (nodeNumber hm hl hr L)).symm))
  atoms := atomNumber L

open PortTrees

def childAt {U V : Type} (j : V) (p : Fin m) : Op m U V→V
  | .atom _=>j
  | .node f=>f p

def kind {U V : Type} : Op m U V→ℕ
  | .atom _=>0
  | .node _=>1

open Lax434930.PolynomialTime Lax429075.Encoding Algorithms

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

noncomputable def setOfKind (k : ℕ) : Finset (Fin v) :=
  Finset.univ.filter (fun j=>kind (c.op j)=k)

private theorem leaf_iff (j : Fin v) : j∈setOfKind c 0 ↔ ∃a,c.op j=.atom a := by
  simp only [setOfKind,Finset.mem_filter,Finset.mem_univ,true_and]
  cases c.op j <;> simp [kind]

private theorem gate_iff (j : Fin v) : j∈setOfKind c 1 ↔ ∃ch,c.op j=.node ch := by
  simp only [setOfKind,Finset.mem_filter,Finset.mem_univ,true_and]
  cases c.op j <;> simp [kind]

noncomputable def leaves : Leaf c ≃ ↥(setOfKind c 0) where
  toFun | ⟨(j,a),h⟩=>⟨j,(leaf_iff c j).mpr ⟨a,h⟩⟩
  invFun | ⟨j,h⟩=>⟨(j,((leaf_iff c j).mp h).choose),((leaf_iff c j).mp h).choose_spec⟩
  left_inv z:=by
    rcases z with ⟨⟨j,a⟩,h⟩
    apply Subtype.ext
    exact congrArg (fun z=>(j,z)) (PortTrees.Op.atom.inj (((leaf_iff c j).mp ((leaf_iff c j).mpr ⟨a,h⟩)).choose_spec.symm.trans h))
  right_inv _:=rfl

noncomputable def gates : Gate c ≃ ↥(setOfKind c 1) where
  toFun | ⟨(j,ch),h⟩=>⟨j,(gate_iff c j).mpr ⟨ch,h⟩⟩
  invFun | ⟨j,h⟩=>⟨(j,((gate_iff c j).mp h).choose),((gate_iff c j).mp h).choose_spec⟩
  left_inv z:=by
    rcases z with ⟨⟨j,ch⟩,h⟩
    apply Subtype.ext
    exact congrArg (fun z=>(j,z)) (PortTrees.Op.node.inj (((gate_iff c j).mp ((gate_iff c j).mpr ⟨ch,h⟩)).choose_spec.symm.trans h))
  right_inv _:=rfl

noncomputable def kept {v : ℕ} {K : Type} (s : Finset (Fin v)) (e : K≃s) : Numbered K :=
  ⟨s.card,e.trans (Directory.atRank s).toEquiv.symm⟩

noncomputable def variableOrder (g : Game) (L : ℕ) : Numbered (Var g L) :=
  ⟨g.leftSize*(L+1)^g.leftAlphabet,(Equiv.prodCongr (Equiv.refl _) finFunctionFinEquiv).trans finProdFinEquiv⟩

def signals (a : Numbered (Atom X l)) (v f n : ℕ) : Numbered (SignalName X l v f n) :=
  transport (SignalName.proxyTypeEquiv _ _ _ _ _).symm <|
    add a (add (pair a (digit (v+1))) (add (digit v) (add (digit (f+1)) (add sole (add (digit (n+1)) a)))))

noncomputable def wires (a : Numbered (Atom X l)) (n : ℕ) : Numbered (Wire c n) :=
  let lit:=kept _ (leaves c)
  let gate:=kept _ (gates c)
  transport (PortProgram.Routes.proxyTypeEquiv _ _ _ _ _ _ _).symm <|
    add a (add (pair a (digit v)) (add lit (add (pair gate (digit m))
      (add (digit f) (add (digit f) (add sole (add sole (add (digit n) (add a a)))))))))

def names {S J W : Type} (s : Numbered S) (x : Numbered X) (j : Numbered J) (w : Numbered W) (m l d : ℕ) :
    Numbered (Name S X J W m l d) :=
  transport (Name.proxyTypeEquiv _ _ _ _ _ _ _).symm <|
    add (pair s (digit m)) (add (pair j (digit m)) (add (pair x (digit l)) (pair w (pair (digit (d+1)) (digit m)))))

def links {J W : Type} (j : Numbered J) (w : Numbered W) (d : ℕ) : Numbered (Link W J d) :=
  transport (Link.proxyTypeEquiv _ _ _).symm (add w (add (pair w (digit d)) (add w j)))

noncomputable def physical {P W : Type} (p : Numbered P) (x : Numbered X) (w : Numbered W) (m q l : ℕ) :
    Numbered (Vertex P X W m q l) :=
  let word : Numbered (PortEvents.Bits m):=⟨_,Fintype.equivFin _⟩
  transport (Vertex.proxyTypeEquiv _ _ _ _ _ _).symm <|
    add (pair p (digit q)) (add (pair w (pair (digit (groups m)) (pair (digit q) word)))
      (add (pair x (digit m)) (add (pair x (pair (digit l) (pair (digit (groups m*q)) word))) sole)))

noncomputable def outputNumber {g : Game} {m L : ℕ} (o : Order g m L) (d q : ℕ) : Numbered (Vertices o d q) :=
  let c:=program o
  let a:Numbered (Global g L):=⟨natom g L,o.atoms⟩
  let var:=variableOrder g L
  let w:=wires c a (natom g L)
  let j:=kept _ (gates c)
  let s:=signals a (nsite g m L) (nroot g m L) (natom g L)
  physical (names s var j w m (L+1) d) var (links j w d) m q (L+1)

noncomputable def layout {g : Game} {m A : ℕ} [Catalogues m A] (hm : 3≤m) (hl : g.leftAlphabet≤A) (hr : g.rightAlphabet≤A) (r : ℕ) :
    PortSchedules.Layout g m :=
  let o:=assemblyOrder (by omega : 0<m) hl hr (PortConstruction.labelBound m)
  let d:=PortCore.relayCount m A r g.leftSize g.rightSize g.edgeCount
  let num:=outputNumber o d (2^m)
  ⟨o,d,num.size,num.equiv⟩

open Lax434930.PolynomialTime Lax429075.Encoding Algorithms

end Lax552819.PortNumber
end

-- Lax552819.WireBanks
section
namespace Lax552819.WireBanks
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

end Lax552819.PortWindows
end

-- Lax552819.VariableHistory
section
set_option synthInstance.maxSize 2048

namespace Lax552819.VariableHistory

open Lax552819 PortProgram PortPhysical PortPaths PortForward PortEvents PortIncidence BankModel BankNetwork ContractionStages GridStrips

open Lax552819.PortWindows Lax552819.WireBanks

variable {X : Type} {m l v f n d q : ℕ} [Fintype X] [DecidableEq X]

variable (c:Program X m l v f) (ix:Atom X l≃Fin n) (hm:0<m)

abbrev H (c:Program X m l v f) (n d:ℕ):=Held (Wire c n) (Gate c) d

abbrev V (c:Program X m l v f) (ix:Atom X l≃Fin n) (hm:0<m) (d q:ℕ):=Points (net (plan c ix) hm d) q

inductive Cell (X A R:Type)
  | hub (x:X) | entry (a:A) | spine (x:X) (i:ℕ) | wire (k:R)
  deriving DecidableEq

abbrev C (c:Program X m l v f) (n d:ℕ):=Cell X (Atom X l) (H c n d)

variable (past:Finset (Atom X l)) (wires:Finset (Wire c n))

def info : H c n d→Option (Wire c n×ℕ)
  | .inl (e,t)=>some (e,2*t.val+1)
  | .inr (.enter e)=>some (e,0)
  | .inr (.next e j)=>some (e,2*j.val+2)
  | .inr (.leave e)=>some (e,2*d+2)
  | .inr (.formula _)=>none

def far (a:Atom X l) (guard:Bool):=2*a.2.val+(if guard then 2 else 1)

def position (a:Atom X l) (guard:Bool) (j:ℕ):=if guard then far a true-j else min (far a false) j

def route (k:H c n d) : C c n d:=
  match info c k with
  | some (.raw a,j)=>if a∈past then .spine a.1 (position a false j) else .wire k
  | some (.guard a,j)=>if a∈past then .spine a.1 (position a true j) else .wire k
  | _=>.wire k

section Support

variable {Z U:Type}

end Support

local notation "sys" => system (net (plan c ix) hm d) q

end Lax552819.VariableHistory
end

-- Lax552819.VariableDelivery
section
set_option synthInstance.maxSize 2048

namespace Lax552819.VariableDelivery

open Lax552819 PortProgram PortPhysical PortPaths PortForward PortEvents PortIncidence BankModel BankNetwork ContractionStages GridStrips

open Lax552819.PortWindows Lax552819.WireBanks Lax552819.VariableHistory

variable {X:Type} {m l v f n d q:ℕ} [Fintype X] [DecidableEq X]

variable (c:Program X m l v f) (ix:Atom X l≃Fin n) (hm:0<m)

variable (past:Finset (Atom X l)) (kept fresh:Finset (Wire c n))

local notation "sys" => system (net (plan c ix) hm d) q

end Lax552819.VariableDelivery
end

-- Lax552819.VariableSpine
section
set_option synthInstance.maxSize 2048

namespace Lax552819.VariableSpine

open Lax552819 PortProgram PortPhysical PortPaths PortForward PortEvents PortIncidence BankModel BankNetwork ContractionStages GridStrips

open Lax552819.PortWindows Lax552819.WireBanks Lax552819.VariableHistory

variable {X:Type} {m l v f n d q:ℕ} [Fintype X] [DecidableEq X]

variable (c:Program X m l v f) (ix:Atom X l≃Fin n) (hm:0<m)

variable (past:Finset (Atom X l)) (wires:Finset (Wire c n))

local notation "sys" => system (net (plan c ix) hm d) q

end Lax552819.VariableSpine
end

-- Lax552819.VariableJoin
section
set_option synthInstance.maxSize 2048

namespace Lax552819.VariableJoin

open Lax552819 PortProgram PortPhysical PortPaths PortEvents PortIncidence BankModel BankNetwork ContractionStages GridStrips

open Lax552819.PortWindows Lax552819.WireBanks Lax552819.VariableHistory Lax552819.VariableSpine

open scoped Classical

variable {X:Type} {m l v f n d q:ℕ} [Fintype X] [DecidableEq X]

variable (c:Program X m l v f) (ix:Atom X l≃Fin n) (hm:0<m)

local notation "sys" => system (net (plan c ix) hm d) q

end Lax552819.VariableJoin
end

-- Lax552819.FinishSignals
section
set_option synthInstance.maxSize 2048

namespace Lax552819.FinishSignals

open Lax552819 PortProgram PortPhysical PortPaths PortEvents PortIncidence BankModel BankNetwork ContractionStages GridStrips Lax228581.TwinWidth

open Lax552819.PortWindows Lax552819.WireBanks Lax552819.VariableHistory

open scoped Classical

section Network

variable {X:Type} {m l v f n d q:ℕ} [Fintype X] [DecidableEq X]

variable (c:Program X m l v f) (ix:Atom X l≃Fin n) (hm:0<m)

inductive NameOf (cell signal gate:Type) (m:ℕ)
  | routed (h:cell)
  | full (s:signal)
  | pin (j:gate) (i:Fin m)
  | formula (j:gate)
  | spare
  deriving DecidableEq

abbrev NameIn (c:Program X m l v f) (n d:ℕ):=NameOf (C c n d) (SignalName X l v f n) (Gate c) m

def label : V c ix hm d q→NameIn c n d
  | .bank (.raw x _ _) .. =>.routed (.hub x)
  | .bank (.ordinary (.formula j) _) .. =>.formula j
  | .bank (.ordinary k _) .. =>.routed (route c Finset.univ (.inr k))
  | .port (.signal (.relay e j _)) _=>.routed (route c Finset.univ (.inl (e,j)))
  | .port (.signal (.pin j i)) _=>.pin j i
  | .port (.signal (.guard x _)) _ | .port (.coordinate x _) _=>.routed (.hub x)
  | .port (.signal (.full (.raw a) _)) _=>.routed (.hub a.1)
  | .port (.signal (.full (.entry a) _)) _=>.routed (.entry a)
  | .port (.signal (.full s _)) _=>.full s
  | .port .spare _=>.spare

end Network

open PortAssembly ProjectionGames ForestOrder

end Lax552819.FinishSignals
end

-- Lax552819.RedSupport
section
namespace Lax552819.RedSupport

open ContractionStages Lax228581.TwinWidth

def red {V : Type} (G : SimpleGraph V) (P : Blocks V) : SimpleGraph (Finset V) :=
  SimpleGraph.fromRel (fun A B=>A∈P ∧ B∈P ∧ ¬Homogeneous G A B)

end Lax552819.RedSupport
end

-- Lax552819.GroupBalls
section
namespace Lax552819.GroupBalls

variable {U I : Type}

def ball (H : SimpleGraph I) (a : I) (r : ℕ) := {b | ∃w : H.Walk a b,w.length≤r}

end Lax552819.GroupBalls
end

-- Lax552819.RadiusFinish
section
set_option synthInstance.maxSize 2048

namespace Lax552819.RadiusFinish

open Lax552819 ContractionStages GridStrips RedSupport GroupBalls BandwidthPaths RoutedPaths

open scoped Classical

def Good {V:Type} (G:SimpleGraph V) (r n:ℕ) (P:Blocks V):Prop:=∀A∈P,(ball (red G P) A r).ncard≤n

section Generic

variable {V E:Type} {L:ℕ} [Fintype V] [DecidableEq V] [DecidableEq E] [Fintype E]

end Generic

def factor (r:ℕ):=(8*r+1)*(2+4*(2*r+1))+2*(2*r+1)

section Network

open PortProgram PortPhysical PortPaths PortEvents PortIncidence BankModel BankNetwork FinishSignals

variable {X:Type} {m l v f n d q:ℕ} [Fintype X] [DecidableEq X]

variable (c:Program X m l v f) (ix:Atom X l≃Fin n) (hm:0<m)

end Network

open ProjectionGames PortAssembly ForestOrder

end Lax552819.RadiusFinish
end

-- Lax552819.EarlyRadius
section
set_option synthInstance.maxSize 2048

namespace Lax552819.EarlyRadius

open ContractionStages GridStrips Widths RadiusFinish Lax228581.TwinWidth

open scoped Classical

open BankNetwork BankModel PortPaths PortProgram FinishSignals

open ProjectionGames ForestOrder PortAssembly

section Network

variable {X:Type} {m l v f n d q:ℕ} [Fintype X] [DecidableEq X]

def Prefix (c:Program X m l v f) (ix:Atom X l≃Fin n) (hm:0<m) (d q r a:ℕ):Prop:=
  let H:=BankNetwork.graph (system (net (plan c ix) hm d) q) q
  Relation.ReflTransGen (fun S T=>Step H (m+88) S T ∧ Good H r (a*m) T) (singletonPartition _)
    (parts (label (d:=d) (q:=q) c ix hm))

end Network

axiom conclude {g:Game} {m A:ℕ} [Catalogues m A] (hm:3≤m) (hl:g.leftAlphabet≤A) (hr:g.rightAlphabet≤A)
    (r a:ℕ) (positive:0<a) (yes:Perfect g):
    let s:=PortNumber.layout hm hl hr r
    Prefix (program s.order) s.order.atoms (by omega) s.length (2^m) r a →
    ∃seq:PartitionSequence (PortSchedules.output hm s).edges (m+88),RedBallBound seq r (max a (factor r)*m)

end Lax552819.EarlyRadius
end
