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

/-- A finite binary string. -/
abbrev Word := List Bool

end Lax434930.PolynomialTime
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

-- Lax429075.Satisfiability
section
namespace Lax429075.Satisfiability
end Lax429075.Satisfiability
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

-- Lax3.FirstOrder
section
namespace Lax3.FirstOrder
end Lax3.FirstOrder
end

-- Lax185574.GaifmanGraph
section
namespace Lax185574.GaifmanGraph

open FirstOrder FirstOrder.Language

universe u v z

variable {L : Language.{u, v}} {V : Type z} [L.Structure V]

/-- The vertices `u` and `v` of the graph `G` are within distance `d`:
some walk from `u` to `v` has length at most `d`. -/
def WithinDist {W : Type*} (G : SimpleGraph W) (d : ℕ) (u v : W) : Prop :=
  ∃ p : G.Walk u v, p.length ≤ d

end Lax185574.GaifmanGraph
end

-- Lax185574.PartialGraphs
section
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

/-- The resolved pairs `R(G) = E(G) ∪ N(G)`, the Gaifman graph of the
partial graph. -/
def resolved (G : PartialGraph V) : SimpleGraph V := G.edge ⊔ G.nonEdge

/-- `Ball^G_r(v)`: the vertices within distance `r` of `v` along
resolved pairs. -/
def ball (G : PartialGraph V) (r : ℕ) (v : V) : Set V :=
  {u | WithinDist G.resolved r v u}

end PartialGraph

end Lax185574.PartialGraphs
end

-- Lax185574.ConstructionSequences
section
namespace Lax185574.ConstructionSequences

open Lax185574.PartialGraphs

universe z

variable {V : Type z}

/-- The pairs `P^G Q^G`: distinct vertices, one of color `P` and the
other of color `Q`. -/
def between (G : PartialGraph V) (P Q : ℕ) : SimpleGraph V :=
  SimpleGraph.fromRel fun x y => G.color x = P ∧ G.color y = Q

/-- `merge_{P,Q}(G)`: the vertices of color `Q` get color `P`. -/
def merge (G : PartialGraph V) (P Q : ℕ) : PartialGraph V :=
  { G with color := fun v => if G.color v = Q then P else G.color v }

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

/-- An initial partial graph: no resolved pairs, and every part is a
singleton. -/
def IsInitial (G : PartialGraph V) : Prop :=
  G.edge = ⊥ ∧ G.nonEdge = ⊥ ∧ Function.Injective G.color

/-- `H` is obtained from `G` by one merge or one resolve. -/
def IsStep (G H : PartialGraph V) : Prop :=
  ∃ P Q : ℕ, (P ≠ Q ∧ H = merge G P Q) ∨ H = resolvePos G P Q ∨
    H = resolveNeg G P Q

/-- `s` is a construction sequence of the graph `G`: it starts with an
initial partial graph, each entry is obtained from the previous one by
one merge or one resolve, and the last entry has a single part, the
edges of `G` as edges and the non-edges of `G` as non-edges. -/
def IsConstructionSequence (G : SimpleGraph V) (s : List (PartialGraph V)) :
    Prop :=
  ∃ h : s ≠ [],
    IsInitial (s.head h) ∧
    (∀ (t : ℕ) (ht : t + 1 < s.length), IsStep s[t] s[t + 1]) ∧
    (∀ u v : V, (s.getLast h).color u = (s.getLast h).color v) ∧
    (s.getLast h).edge = G ∧ (s.getLast h).nonEdge = Gᶜ

open Lax185574.Encoding

end Lax185574.ConstructionSequences
end

-- Lax185574.ConstructionWidth
section
namespace Lax185574.ConstructionWidth

open Lax185574.PartialGraphs

universe z

variable {V : Type z}

/-- The radius-`r` width of the sequence `s`: the largest number of
parts of `s[t]` that meet a ball of radius `r` in the resolved pairs of
`s[t]`. -/
noncomputable def constructionWidth (r : ℕ) (s : List (PartialGraph V)) : ℕ :=
  sSup {K | ∃ (t : ℕ) (ht : t < s.length) (v : V),
    K = ((s[t]).color '' (s[t]).ball r v).ncard}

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

/-- `G` has a partition sequence in which every part has red degree at most
`d`. -/
def HasTwinWidthAtMost {V : Type} [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) (d : ℕ) : Prop :=
  Nonempty (PartitionSequence G d)

/-- The twin-width of a finite simple graph: the least `d` such that the
graph has a partition sequence in which every part has red degree at most
`d`. -/
noncomputable def twinWidth {V : Type} [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) : ℕ :=
  sInf {d | HasTwinWidthAtMost G d}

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

noncomputable def matrix (n : ℕ) (R : Fin n → Fin n → Prop) : Word := by
  classical
  exact (List.ofFn fun i => List.ofFn fun j => decide (R i j)).flatten

noncomputable def Graph.bits (G : Graph) : Word :=
  encodeNat G.n ++ matrix G.n G.edges.Adj

inductive Parameter
  | twin
  | merge (radius : ℕ)
  deriving DecidableEq

abbrev Construction (G : Graph) :=
  {s : List (PartialGraph (Fin G.n)) // IsConstructionSequence G.edges s}

def Certificate : Parameter → Graph → Type
  | .twin, G => (d : ℕ) × PartitionSequence G.edges d
  | .merge _, G => Construction G

noncomputable def contractionWidth {G : Graph} {d : ℕ} (s : PartitionSequence G.edges d) : ℕ :=
  (Finset.range (s.stepCount + 1)).sup fun i => (s.partition i).sup (redDegree G.edges (s.partition i))

noncomputable def width {G : Graph} : (p : Parameter) → Certificate p G → ℕ
  | .twin, s => contractionWidth s.2
  | .merge r, s => constructionWidth r s.val

noncomputable def optimum (p : Parameter) (G : Graph) : ℕ :=
  match p with
  | .twin => twinWidth G.edges
  | .merge r => sInf (Set.range (fun s : Construction G => constructionWidth r s.val))

noncomputable def certificateBits {G : Graph} : (p : Parameter) → Certificate p G → Word
  | .twin, ⟨_, s⟩ => encodeNat s.stepCount ++ (List.range (s.stepCount+1)).flatMap fun i =>
      matrix G.n fun u v => ∃ B ∈ s.partition i, u ∈ B ∧ v ∈ B
  | .merge _, s => encodeNat s.val.length ++ s.val.flatMap fun h =>
      matrix G.n (fun u v => h.color u = h.color v) ++ matrix G.n h.edge.Adj ++
        matrix G.n h.nonEdge.Adj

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

/-- A polynomial graph writer, also usable with any fixed threshold prefix. -/
structure Family (p : Parameter) where
  graph : Word → Graph
  sequence : (x : Word) → Certificate p (graph x)
  writeGraph : Poly id Graph.bits graph
  writeSequence : Poly id id fun x => certificateBits p (sequence x)
  writeQuery : ∀ t : ℕ, Poly id Request.bits fun x => ⟨graph x, some t⟩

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

def Game.bits (g : Game) : Word :=
  encodeNat g.leftSize ++ encodeNat g.rightSize ++ encodeNat g.leftAlphabet ++ encodeNat g.rightAlphabet ++
  encodeNat g.edgeCount ++ (List.ofFn fun e => encodeNat (g.left e).val ++ encodeNat (g.right e).val ++
    (List.ofFn fun i => encodeNat (g.project e i).val).flatten).flatten

end Lax552819.ProjectionGames
end

-- Lax552819.LocalTests
section
namespace Lax552819.LocalTests

open ProjectionGames

abbrev Selections (g : Game) (L : ℕ) :=
  Fin g.leftSize → (Fin g.leftAlphabet → Fin (L+1)) → Finset (Fin (L+1))

def HasLocalWitnesses (g : Game) (m L : ℕ) : Prop :=
  ∃ W : Selections g L, (∀ x f, (W x f).card ≤ L) ∧
    ∀ (y : Fin g.rightSize) (E : Finset (Fin g.edgeCount)),
      E.card = m → (∀ e ∈ E, g.right e = y) →
      ∃ T : Finset (LeftLabels g × Fin g.rightAlphabet), T.Nonempty ∧ T.card ≤ m-1 ∧
        (∀ e ∈ E, ∀ a ∈ T, g.project e (a.1 (g.left e)) = a.2) ∧
        ∀ e ∈ E, ∀ f b, (∀ a ∈ T, f (a.1 (g.left e)) = b) → b ∈ W (g.left e) f

end Lax552819.LocalTests
end

-- Lax552819.PortConstruction
section
namespace Lax552819.PortConstruction

open Widths Algorithms ProjectionGames Lax434930.PolynomialTime

def labelBound (m : ℕ) : ℕ := m*(2^(m-2)+1)

structure Schedules (games : Word → Game) (m r c a b : ℕ) where
  twin : Family .twin
  one : Family (.merge 1)
  radius : Family (.merge r)
  sameOne : ∀ x, one.graph x = twin.graph x
  sameRadius : ∀ x, radius.graph x = twin.graph x
  coarseTwin : ∀ x, width .twin (twin.sequence x) ≤ c*m*2^m
  coarseOne : ∀ x, width (.merge 1) (one.sequence x) ≤ c*m*2^m
  coarseRadius : ∀ x, width (.merge r) (radius.sequence x) ≤ 2^(b*m)
  perfectTwin : ∀ x, Perfect (games x) → optimum .twin (twin.graph x) ≤ m+c
  perfectRadius : ∀ x, Perfect (games x) → optimum (.merge r) (twin.graph x) ≤ a*m

structure PortGraphs (games : Word → Game) (m r c a b : ℕ) extends Schedules games m r c a b where
  decode : ∀ x, optimum (.merge 1) (twin.graph x) ≤ 2^(m-2) →
    LocalTests.HasLocalWitnesses (games x) m (labelBound m)

end Lax552819.PortConstruction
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

variable (W : System P F m)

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

-- Lax552819.ForestOrder
section
namespace Lax552819.ForestOrder
end Lax552819.ForestOrder
end

-- Lax552819.WireBanks
section
namespace Lax552819.WireBanks
end Lax552819.WireBanks
end

-- Lax552819.PortWindows
section
namespace Lax552819.PortWindows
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

variable (past:Finset (Atom X l)) (wires:Finset (Wire c n))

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

-- Lax552819.SharpCore
section
set_option synthInstance.maxSize 2048

namespace Lax552819.SharpCore

open Lax552819 Widths ProjectionGames ForestOrder Lax228581.TwinWidth

axiom base_construction (m:ℕ) (hm:88≤m) (games:Lax434930.PolynomialTime.Word→Game) (alphabet:ℕ)
    (writer:Algorithms.Poly id Game.bits games) (bounds:∀x,(games x).leftAlphabet≤alphabet ∧ (games x).rightAlphabet≤alphabet):
    Nonempty (PortConstruction.PortGraphs games m 1 90 91 5)

end Lax552819.SharpCore
end
