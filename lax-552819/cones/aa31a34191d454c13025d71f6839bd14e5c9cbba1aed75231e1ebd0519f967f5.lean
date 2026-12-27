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
end Lax434930.PolynomialTime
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

-- Lax429075.Encoding
section
namespace Lax429075.Encoding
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

inductive Parameter
  | twin
  | merge (radius : ℕ)
  deriving DecidableEq

abbrev Construction (G : Graph) :=
  {s : List (PartialGraph (Fin G.n)) // IsConstructionSequence G.edges s}

noncomputable def optimum (p : Parameter) (G : Graph) : ℕ :=
  match p with
  | .twin => twinWidth G.edges
  | .merge r => sInf (Set.range (fun s : Construction G => constructionWidth r s.val))

end Lax552819.Widths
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

def Evaluates (X : C.Choice) (f : C.G → Prop) := ∀ g, f g ↔
  if C.isOr g then ∃ e, C.target e = g ∧ C.value X f (C.source e)
  else ∀ e, C.target e = g → C.value X f (C.source e)

def Accepts (X : C.Choice) := ∃ f, C.Evaluates X f ∧ f C.output

end Circuit

end Lax552819.MCP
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

def Thin (X : C.Choice) := ∀ i, (X i).card ≤ 1

def cap (C : Circuit) (m y : ℕ) := 2*m*side m y + C.arity + m + 1

def coefficient (r : ℕ) := 1+5 * ∑ j ∈ Finset.range (r+1), (14:ℕ)^j

def radiusLimit (C : Circuit) (r m y : ℕ) := coefficient r * cap C m y

def budget (C : Circuit) (m M : ℕ) := C.arity + m + M + 20

end Lax552819.StateModel
end

-- Lax552819.StateWidths
section
namespace Lax552819.StateWidths

open Lax552819.Widths Lax552819.MCP Lax552819.StateModel

variable {C : Circuit} {s m y r : ℕ} {G : Graph}

axiom twin (h : Named C s m y G) (hr : 0 < r) (gap : 2*r ≤ s)
    {M H k : ℕ} (base : 2 ≤ M) (len : 2*H+2 ≤ s) (space : 4*C.size ≤ M^H)
    (kr : radiusLimit C r m y ≤ k) (kt : budget C m M ≤ k)
    {X : C.Choice} (thin : Thin X) (sat : C.Accepts X) :
    optimum .twin G ≤ k

end Lax552819.StateWidths
end
