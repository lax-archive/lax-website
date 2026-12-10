-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Lean.Elab.Deriving.Basic
import Lean.Elab.Deriving.Util
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Walk.Basic
import Mathlib.Data.ENat.Basic
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Fin.VecNotation
import Mathlib.Data.Finset.Image
import Mathlib.Data.Finset.Sort
import Mathlib.Data.List.Lex
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Nat.Notation
import Mathlib.Data.Rat.Defs
import Mathlib.Data.Set.Card
import Mathlib.ModelTheory.Basic
import Mathlib.ModelTheory.Satisfiability
import Mathlib.Order.ConditionallyCompleteLattice.Basic

-- Lax185574.Encoding
section
namespace Lax185574.Encoding

universe u

/-- An encoding of the values of `α` as lists of natural numbers. -/
class Encode (α : Type u) where
  /-- The list of numbers encoding a value. -/
  encode : α → List ℕ

export Encode (encode)

/-- The size `‖a‖` of a value, as used in running-time bounds: the
length of its encoding. -/
def wordLength {α : Type u} [Encode α] (a : α) : ℕ := (encode a).length

/-- A natural number is encoded as itself. -/
instance : Encode ℕ where
  encode n := [n]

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
namespace Lax3.FirstOrder.Sat
end Lax3.FirstOrder.Sat

namespace Lax3.FirstOrder.rank
end Lax3.FirstOrder.rank

namespace Lax3.FirstOrder

/-- Formulas of first-order logic over the adjacency signature, with
`k` free variables. Variables are `Fin k`, and the quantifier binds the
*new last* index. -/
inductive FO : ℕ → Type
  /-- The vertices `i` and `j` are adjacent. -/
  | adj {k : ℕ} (i j : Fin k) : FO k
  /-- The vertices `i` and `j` are equal. -/
  | eq {k : ℕ} (i j : Fin k) : FO k
  /-- Negation. -/
  | not {k : ℕ} (φ : FO k) : FO k
  /-- Conjunction. -/
  | and {k : ℕ} (φ ψ : FO k) : FO k
  /-- There is a vertex satisfying `φ`, bound at the last index. -/
  | ex {k : ℕ} (φ : FO (k + 1)) : FO k

variable {n : ℕ}

end Lax3.FirstOrder
end

-- Lax185574.Encodings
section
namespace Lax185574.Encodings

open Lax185574.Encoding Lax185574.Graphs Lax185574.FirstOrderLogic

universe u

-- Invoke the original deriving handler without a separate module import.
run_cmd do
  unless ← _root_.Lax185574.Encoding.mkEncodeHandler #[``_root_.Bool, ``_root_.Fin, ``_root_.Prod, ``_root_.Sum, ``_root_.Option, ``_root_.Int, ``_root_.Rat, ``_root_.Empty, ``_root_.Lax185574.FirstOrderLogic.Formula, ``_root_.Lax3.FirstOrder.FO] do
    throwError "Dependency cone: deriving handler declined the target types"

/-- A list is encoded by its length, followed by the encodings of its
entries. -/
instance {α : Type u} [Encode α] : Encode (List α) where
  encode l := l.length :: (l.map encode).flatten

/-- A family indexed by `Fin n` is encoded as the list of its members. -/
instance {α : Type u} {n : ℕ} [Encode α] : Encode (Fin n → α) where
  encode f := encode (List.ofFn f)

/-- A finite set is encoded by the list of the encodings of its elements,
in increasing lexicographic order. -/
instance {α : Type u} [Encode α] : Encode (Finset α) where
  encode S := encode ((S.image encode).sort (· ≤ ·))

/-- A number `d` or `∞` is encoded as one number, `d + 1` for `d` and
`0` for `∞`. -/
instance : Encode ℕ∞ where
  encode d := [if d = ⊤ then 0 else d.toNat + 1]

open Classical in
/-- A graph of mathlib on `Fin n` is encoded by the family of the
neighborhoods of its vertices. -/
noncomputable instance {n : ℕ} : Encode (SimpleGraph (Fin n)) where
  encode H := encode fun v : Fin n => Finset.univ.filter (H.Adj v)

open Classical in
/-- A graph is encoded by the family of the neighborhoods of its
vertices. -/
noncomputable instance : Encode Graph where
  encode G := encode fun v : Fin G.n => ({u | G.Adj v u} : Finset (Fin G.n))

end Lax185574.Encodings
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

/-- The relation symbols of partial graphs: edges, non-edges and one
unary symbol per color. -/
inductive Rel : ℕ → Type
  | edge : Rel 2
  | nonEdge : Rel 2
  | color (Y : ℕ) : Rel 1

/-- The language of partial graphs. -/
def language : Language :=
  ⟨fun _ => Empty, Rel⟩
  deriving Language.IsRelational

/-- A partial graph as a relational structure. -/
@[implicit_reducible]
def PartialGraph.structure (G : PartialGraph V) : language.Structure V where
  funMap f := isEmptyElim f
  RelMap
    | .edge => fun x => G.edge.Adj (x 0) (x 1)
    | .nonEdge => fun x => G.nonEdge.Adj (x 0) (x 1)
    | .color Y => fun x => G.color (x 0) = Y

open Lax185574.Encoding in
/-- A partial graph on `Fin n` is encoded by the family of its colors,
then its edges and then its non-edges, each graph as in
`Lax185574.Encodings`. So the encoding is `n` and the `n` colors, then
`n` and for every vertex in order the set of its neighbors along edges,
then `n` and for every vertex the set of its neighbors along non-edges.
It is determined by the partial graph and has length O(‖G‖). Running
times are stated in terms of ‖G‖, which is only meaningful for an
encoding without padding. The edges and non-edges are relations, so the
encoding is not derived. -/
noncomputable instance {n : ℕ} : Encode (PartialGraph (Fin n)) where
  encode G := encode (G.color, G.edge, G.nonEdge)

end Lax185574.PartialGraphs
end

-- Lax3.ColoredGraphs
section
namespace Lax3
end Lax3

namespace Lax3.ColoredGraphs
end Lax3.ColoredGraphs
end

-- Lax3.DistFO
section
namespace Lax3.DistFO.DRank
end Lax3.DistFO.DRank

namespace Lax3.DistFO.DistFO
end Lax3.DistFO.DistFO

namespace Lax3.DistFO.IsLocal
end Lax3.DistFO.IsLocal

namespace Lax3.DistFO.Sat
end Lax3.DistFO.Sat

namespace Lax3.DistFO.rename
end Lax3.DistFO.rename

namespace Lax3.DistFO.DistFO.adj
end Lax3.DistFO.DistFO.adj

namespace Lax3.DistFO.DistFO.and
end Lax3.DistFO.DistFO.and

namespace Lax3.DistFO.DistFO.color
end Lax3.DistFO.DistFO.color

namespace Lax3.DistFO.DistFO.distColorLt
end Lax3.DistFO.DistFO.distColorLt

namespace Lax3.DistFO.DistFO.distLe
end Lax3.DistFO.DistFO.distLe

namespace Lax3.DistFO.DistFO.eq
end Lax3.DistFO.DistFO.eq

namespace Lax3.DistFO.DistFO.exL
end Lax3.DistFO.DistFO.exL

namespace Lax3.DistFO.DistFO.exU
end Lax3.DistFO.DistFO.exU

namespace Lax3.DistFO.DistFO.not
end Lax3.DistFO.DistFO.not

namespace Lax3.DistFO

open Lax3.ColoredGraphs

/-- The lower horizon function ρ⁻ of the source: the largest radius a
distance atom of distance rank `(k, q)` may carry. -/
def rhoMinus (k q : ℕ) : ℕ := 9 ^ ((k + q + 1) * q)

/-- The upper horizon function ρ⁺ of the source: the largest radius a
local quantifier may guard at, one rank level in. -/
def rhoPlus (k q : ℕ) : ℕ := 9 ^ ((k + q) * (q + 1))

variable {L n : ℕ}

end Lax3.DistFO
end

-- Lax185574.DistanceLogic
section
namespace Lax185574.DistanceLogic

open Lax185574.PartialGraphs Lax185574.GaifmanGraph Lax185574.Encoding

open Lax3.DistFO (rhoMinus rhoPlus)

/-- Formulas of distance logic over partial graphs with `ℓ` free
variables. -/
inductive DistFO : ℕ → Type
  /-- `xᵢ = xⱼ`. -/
  | eq {ℓ : ℕ} (i j : Fin ℓ) : DistFO ℓ
  /-- `E(xᵢ, xⱼ)`. -/
  | edge {ℓ : ℕ} (i j : Fin ℓ) : DistFO ℓ
  /-- `N(xᵢ, xⱼ)`. -/
  | nonEdge {ℓ : ℕ} (i j : Fin ℓ) : DistFO ℓ
  /-- `Y(xᵢ)`. -/
  | color {ℓ : ℕ} (Y : ℕ) (i : Fin ℓ) : DistFO ℓ
  /-- `dist(xᵢ, xⱼ) ≤ r`. -/
  | distLe {ℓ : ℕ} (r : ℕ) (i j : Fin ℓ) : DistFO ℓ
  /-- `dist(xᵢ, Y) < r`. -/
  | distColorLt {ℓ : ℕ} (r Y : ℕ) (i : Fin ℓ) : DistFO ℓ
  /-- Negation. -/
  | not {ℓ : ℕ} (φ : DistFO ℓ) : DistFO ℓ
  /-- Conjunction. -/
  | and {ℓ : ℕ} (φ ψ : DistFO ℓ) : DistFO ℓ
  /-- `∃y (dist(xᵢ, y) ≤ s ∧ φ(x̄ y))`, binding the new last variable. -/
  | exLocal {ℓ : ℕ} (i : Fin ℓ) (s : ℕ) (φ : DistFO (ℓ + 1)) : DistFO ℓ

-- Invoke the original deriving handler without a separate module import.
run_cmd do
  unless ← _root_.Lax185574.Encoding.mkEncodeHandler #[``_root_.Lax185574.DistanceLogic.DistFO] do
    throwError "Dependency cone: deriving handler declined the target types"

namespace DistFO

/-- The formula is an atom. -/
def IsAtom {ℓ : ℕ} : DistFO ℓ → Prop
  | .not _ | .and _ _ | .exLocal _ _ _ => False
  | _ => True

/-- Some walk of length less than `r` joins `u` and `v`. -/
def WithinDistLt {W : Type*} (G : SimpleGraph W) (r : ℕ) (u v : W) : Prop :=
  ∃ p : G.Walk u v, p.length < r

variable {V : Type*}

/-- Satisfaction in the partial graph `G` under the assignment `m` of
vertices to the free variables. -/
def Sat (G : PartialGraph V) : {ℓ : ℕ} → (Fin ℓ → V) → DistFO ℓ → Prop
  | _, m, .eq i j => m i = m j
  | _, m, .edge i j => G.edge.Adj (m i) (m j)
  | _, m, .nonEdge i j => G.nonEdge.Adj (m i) (m j)
  | _, m, .color Y i => G.color (m i) = Y
  | _, m, .distLe r i j => WithinDist G.resolved r (m i) (m j)
  | _, m, .distColorLt r Y i => ∃ v, G.color v = Y ∧ WithinDistLt G.resolved r (m i) v
  | _, m, .not φ => ¬ Sat G m φ
  | _, m, .and φ ψ => Sat G m φ ∧ Sat G m ψ
  | _, m, .exLocal i s φ =>
      ∃ v, WithinDist G.resolved s (m i) v ∧ Sat G (Fin.snoc m v) φ

/-- `DRank k q φ`: the formula `φ` has distance rank `(k, q)`. -/
inductive DRank : ℕ → ℕ → {ℓ : ℕ} → DistFO ℓ → Prop
  | eq {k q ℓ : ℕ} (i j : Fin ℓ) : DRank k q (.eq i j)
  | edge {k q ℓ : ℕ} (i j : Fin ℓ) : DRank k q (.edge i j)
  | nonEdge {k q ℓ : ℕ} (i j : Fin ℓ) : DRank k q (.nonEdge i j)
  | color {k q ℓ : ℕ} (Y : ℕ) (i : Fin ℓ) : DRank k q (.color Y i)
  | distLe {k q ℓ : ℕ} (r : ℕ) (i j : Fin ℓ) :
      r ≤ rhoMinus k q → DRank k q (.distLe r i j)
  | distColorLt {k q ℓ : ℕ} (r Y : ℕ) (i : Fin ℓ) :
      r ≤ rhoPlus k q → DRank k q (.distColorLt r Y i)
  | not {k q ℓ : ℕ} {φ : DistFO ℓ} : DRank k q φ → DRank k q (.not φ)
  | and {k q ℓ : ℕ} {φ ψ : DistFO ℓ} :
      DRank k q φ → DRank k q ψ → DRank k q (.and φ ψ)
  | exLocal {k q ℓ : ℕ} (i : Fin ℓ) {φ : DistFO (ℓ + 1)} :
      DRank (k + 1) q φ → DRank k (q + 1) (.exLocal i (rhoPlus (k + 1) q) φ)

end DistFO

end Lax185574.DistanceLogic
end

-- Lax185574.TypeTrees
section
namespace Lax185574.TypeTrees

open Lax185574.PartialGraphs Lax185574.GaifmanGraph Lax185574.Encoding

open Lax185574.DistanceLogic Lax185574.DistanceLogic.DistFO

open Lax3.DistFO (rhoMinus rhoPlus)

/-- `Node q ℓ`: the roots of the type trees of depth `q` and arity `ℓ`.
A root of depth `0` is its set of atoms. A root of depth `q + 1` is its
set of atoms together with its set of extensions, pairs of a guard and
a root of depth `q` and arity `ℓ + 1`. -/
def Node : ℕ → ℕ → Type
  | 0, ℓ => Finset (DistFO ℓ)
  | q + 1, ℓ => Finset (DistFO ℓ) × Finset (Fin ℓ × Node q (ℓ + 1))

/-- A root of depth `0` is encoded by its set of atoms. A root of depth
`q + 1` is encoded by its set of atoms followed by its set of
extensions. `Node` is defined by recursion on the depth and is not an
inductive type, so its encoding is given by the same recursion. -/
@[instance_reducible] def Node.instEncode : (q ℓ : ℕ) → Encode (Node q ℓ)
  | 0, ℓ => inferInstanceAs (Encode (Finset (DistFO ℓ)))
  | q + 1, ℓ =>
      letI := Node.instEncode q (ℓ + 1)
      inferInstanceAs (Encode (Finset (DistFO ℓ) × Finset (Fin ℓ × Node q (ℓ + 1))))

instance {q ℓ : ℕ} : Encode (Node q ℓ) := Node.instEncode q ℓ

/-- A type tree: its rank `(k, q)`, its arity `ℓ` and its root. -/
structure TypeTree where
  /-- The first component of the rank. -/
  k : ℕ
  /-- The depth, the second component of the rank. -/
  q : ℕ
  /-- The arity. -/
  ℓ : ℕ
  /-- The root. -/
  root : Node q ℓ

-- Invoke the original deriving handler without a separate module import.
run_cmd do
  unless ← _root_.Lax185574.Encoding.mkEncodeHandler #[``_root_.Lax185574.TypeTrees.TypeTree] do
    throwError "Dependency cone: deriving handler declined the target types"

variable {V : Type*}

/-- The finite set with the elements of `S`, and `∅` if `S` is
infinite. -/
noncomputable def finsetOf {α : Type*} (S : Set α) : Finset α :=
  open Classical in if h : S.Finite then h.toFinset else ∅

/-- `atp_{k,q}(a)`: the atoms of distance rank `(k, q)` satisfied by the
tuple `a`. -/
def atp (G : PartialGraph V) (k q : ℕ) {ℓ : ℕ} (a : Fin ℓ → V) : Set (DistFO ℓ) :=
  {φ | IsAtom φ ∧ DRank k q φ ∧ Sat G a φ}

/-- The root of `tree_{k,q}(a)`: the atoms of `atp_{k,q}(a)` and, for
`q ≥ 1`, the extensions `(i, tree_{k+1,q−1}(a b))`. -/
noncomputable def node (G : PartialGraph V) : (k q : ℕ) → {ℓ : ℕ} → (Fin ℓ → V) → Node q ℓ
  | k, 0, _, a => finsetOf (atp G k 0 a)
  | k, q + 1, ℓ, a =>
      (finsetOf (atp G k (q + 1) a),
       finsetOf {e | ∃ (i : Fin ℓ) (b : V),
          WithinDist G.resolved (rhoPlus (k + 1) q) (a i) b ∧
          e = (i, node G (k + 1) q (Fin.snoc a b))})

/-- `tree_{k,q}(a)`. -/
noncomputable def tree (G : PartialGraph V) (k q : ℕ) {ℓ : ℕ} (a : Fin ℓ → V) : TypeTree :=
  ⟨k, q, ℓ, node G k q a⟩

end Lax185574.TypeTrees
end

-- Lax185574.ConstructionSequences
section
namespace Lax185574.ConstructionSequences
end Lax185574.ConstructionSequences

namespace Lax185574.ConstructionSequences.Script
end Lax185574.ConstructionSequences.Script

namespace Lax185574.ConstructionSequences.Step
end Lax185574.ConstructionSequences.Step

namespace Lax185574.ConstructionSequences.Step.merge
end Lax185574.ConstructionSequences.Step.merge

namespace Lax185574.ConstructionSequences.Step.resolveNeg
end Lax185574.ConstructionSequences.Step.resolveNeg

namespace Lax185574.ConstructionSequences.Step.resolvePos
end Lax185574.ConstructionSequences.Step.resolvePos
end

-- Lax185574.FirstOrderTypes
section
namespace Lax185574.FirstOrderTypes

open FirstOrder FirstOrder.Language

universe u v w z

variable {L : Language.{u, v}}

/-- The quantifier rank of a formula: the nesting depth of its
quantifiers. -/
def quantifierRank {α : Type w} : {n : ℕ} → L.BoundedFormula α n → ℕ
  | _, .falsum => 0
  | _, .equal _ _ => 0
  | _, .rel _ _ => 0
  | _, .imp φ ψ => max (quantifierRank φ) (quantifierRank ψ)
  | _, .all φ => quantifierRank φ + 1

variable {V : Type z}

section

variable [L.Structure V]

/-- The type `tp_q(v̄)` of quantifier rank `q` of the tuple `v`: the
formulas of quantifier rank at most `q`, without parameters, that hold
of `v`. -/
def rankType (q : ℕ) {k : ℕ} (v : Fin k → V) : Set (L.Formula (Fin k)) :=
  {φ | quantifierRank φ ≤ q ∧ φ.Realize v}

/-- `Types_{k,q}(X)`: the types of quantifier rank `q` of the `k`-tuples
from `X`. -/
def types (k q : ℕ) (X : Set V) : Set (Set (L.Formula (Fin k))) :=
  rankType q '' {v : Fin k → V | ∀ i, v i ∈ X}

/-- `|Types_{k,q}(X)|`: the number of types of quantifier rank `q`
realized by `k`-tuples from `X`. -/
noncomputable def typeCount (k q : ℕ) (X : Set V) : ℕ :=
  (types (L := L) k q X).ncard

end

end Lax185574.FirstOrderTypes
end

-- Lax185574.Width
section
namespace Lax185574.Width

open Lax185574.PartialGraphs Lax185574.FirstOrderTypes

universe z

variable {V : Type z}

/-- The number of types of `q`-tuples of quantifier rank `q`, in the
partial graph `G`, realized by tuples from the set `X`. -/
noncomputable def partialTypeCount (G : PartialGraph V) (k q : ℕ) (X : Set V) : ℕ :=
  @typeCount language V G.structure k q X

end Lax185574.Width
end

-- Lax185574.TypeTreeSizes
section
namespace Lax185574.TypeTreeSizes

open Lax185574.PartialGraphs Lax185574.Encoding Lax185574.TypeTrees Lax185574.Width

open Lax3.DistFO (rhoMinus rhoPlus)

/-- **Type tree sizes, size.** The size of the type tree of a vertex is
polynomial in the number of `d`-types of `d`-tuples from its ball. -/
axiom tree_length_le (k q : ℕ) (hk : 1 ≤ k) :
    ∃ c a : ℕ, ∀ (n : ℕ) (G : PartialGraph (Fin n)) (v : Fin n),
      wordLength (tree G k q ![v]) ≤
        c * (partialTypeCount G (rhoPlus k q + k + q) (rhoPlus k q + k + q)
          (G.ball (rhoPlus k q) v) + 1) ^ a

end Lax185574.TypeTreeSizes
end
