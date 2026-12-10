-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Lean.Elab.Deriving.Basic
import Lean.Elab.Deriving.Util
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Metric
import Mathlib.Combinatorics.SimpleGraph.Walk.Basic
import Mathlib.Data.ENat.Basic
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Fin.VecNotation
import Mathlib.Data.Finset.Image
import Mathlib.Data.Finset.Sort
import Mathlib.Data.List.Basic
import Mathlib.Data.List.Lex
import Mathlib.Data.Nat.Notation
import Mathlib.Data.Rat.Defs
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Card
import Mathlib.ModelTheory.Basic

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

-- Lax808846.Ram
section
namespace Lax808846.Ram

/-- An instruction. Every number naming a cell is read, except that
the first one names the destination for instructions that write a cell,
and the cell holding the destination address for `store`. `set` carries
a literal value; `jump`, `jzero`, and `jeof` carry program labels,
which are not data-memory addresses. -/
inductive Instr
  /-- Set cell `a` to the literal `n`. -/
  | set (a n : ℕ)
  /-- Set cell `a` to the contents of the cell whose address cell `b`
  holds. -/
  | load (a b : ℕ)
  /-- Set the cell whose address cell `a` holds to the contents of cell
  `b`. -/
  | store (a b : ℕ)
  /-- Set cell `a` to the sum of cells `b` and `c`, wrapping around
  modulo `2 ^ w`. -/
  | add (a b c : ℕ)
  /-- Set cell `a` to the difference of cells `b` and `c`, truncated at
  zero rather than wrapping around. -/
  | sub (a b c : ℕ)
  /-- Set cell `a` to the product of cells `b` and `c`, wrapping around
  modulo `2 ^ w`. -/
  | mul (a b c : ℕ)
  /-- Set cell `a` to the quotient of cells `b` and `c`, rounding
  towards zero; division by zero yields zero. -/
  | div (a b c : ℕ)
  /-- Set cell `a` to the bitwise conjunction of cells `b` and `c`. -/
  | and (a b c : ℕ)
  /-- Set cell `a` to cell `b` shifted left by the number of bits cell
  `c` holds, wrapping around modulo `2 ^ w`; a shift by `w` or more
  yields zero. -/
  | shiftl (a b c : ℕ)
  /-- Set cell `a` to the bitwise complement `2 ^ w - 1 - m[b]` of cell
  `b` within the word length. -/
  | not (a b : ℕ)
  /-- Continue at instruction `l`. -/
  | jump (l : ℕ)
  /-- Continue at instruction `l` if cell `a` is zero. -/
  | jzero (a l : ℕ)
  /-- Continue at instruction `l` exactly when the remaining input tape
  is empty. This test does not consume input. -/
  | jeof (l : ℕ)
  /-- Write the original input length, reduced to a word, into cell `a`. -/
  | inputLength (a : ℕ)
  /-- Read original input at the word index in cell `b` into cell `a`,
  returning zero outside the input. Read the index before writing `a`,
  even when the two cell addresses coincide. Do not consume input. -/
  | inputLoad (a b : ℕ)
  /-- Halt. -/
  | halt
  /-- Read the next number of the input tape into cell `a`, or halt if
  the tape is exhausted. -/
  | read (a : ℕ)
  /-- Append the contents of cell `a` to the output tape. -/
  | write (a : ℕ)

/-- A program: a finite sequence of instructions, numbered from `0`. -/
abbrev Program : Type := List Instr

/-- A machine state: the program counter, the contents of every memory
cell, the immutable original input array, the remaining sequential input
tape, and the output tape written so far. -/
structure State where
  /-- The number of the instruction to be executed next. -/
  pc : ℕ
  /-- The contents of the memory cells; only the cells with number below
  `2 ^ w` are ever addressed. -/
  mem : ℕ → ℕ
  /-- The original read-only input, unchanged by every instruction. -/
  input : List ℕ
  /-- The numbers still to be read from the input tape. -/
  inp : List ℕ
  /-- The numbers written to the output tape so far. -/
  out : List ℕ

/-- The memory `m` with cell `a` set to `v`, at word length `w`: the
address and the value written are both taken modulo `2 ^ w`. -/
def setCell (w : ℕ) (m : ℕ → ℕ) (a v : ℕ) : ℕ → ℕ :=
  fun b => if b = a % 2 ^ w then v % 2 ^ w else m b

/-- The effect of one instruction on the state at word length `w`, or
`none` if it halts the machine, which a `halt` instruction and a read
from an exhausted input tape do. Data values, input indices, and
data-memory addresses are reduced modulo `2 ^ w`; program labels and
the counter are not. -/
def Instr.effect (w : ℕ) : Instr → State → Option State
  | set a n, s => some { s with pc := s.pc + 1, mem := setCell w s.mem a n }
  | load a b, s =>
      some
        { s with
          pc := s.pc + 1
          mem := setCell w s.mem a (s.mem (s.mem (b % 2 ^ w) % 2 ^ w)) }
  | store a b, s =>
      some
        { s with
          pc := s.pc + 1
          mem := setCell w s.mem (s.mem (a % 2 ^ w)) (s.mem (b % 2 ^ w)) }
  | add a b c, s =>
      some
        { s with
          pc := s.pc + 1
          mem := setCell w s.mem a (s.mem (b % 2 ^ w) + s.mem (c % 2 ^ w)) }
  | sub a b c, s =>
      some
        { s with
          pc := s.pc + 1
          mem := setCell w s.mem a (s.mem (b % 2 ^ w) - s.mem (c % 2 ^ w)) }
  | mul a b c, s =>
      some
        { s with
          pc := s.pc + 1
          mem := setCell w s.mem a (s.mem (b % 2 ^ w) * s.mem (c % 2 ^ w)) }
  | div a b c, s =>
      some
        { s with
          pc := s.pc + 1
          mem := setCell w s.mem a (s.mem (b % 2 ^ w) / s.mem (c % 2 ^ w)) }
  | and a b c, s =>
      some
        { s with
          pc := s.pc + 1
          mem := setCell w s.mem a (Nat.land (s.mem (b % 2 ^ w)) (s.mem (c % 2 ^ w))) }
  | shiftl a b c, s =>
      some
        { s with
          pc := s.pc + 1
          mem := setCell w s.mem a (s.mem (b % 2 ^ w) * 2 ^ s.mem (c % 2 ^ w)) }
  | not a b, s =>
      some
        { s with
          pc := s.pc + 1
          mem := setCell w s.mem a (2 ^ w - 1 - s.mem (b % 2 ^ w)) }
  | jump l, s => some { s with pc := l }
  | jzero a l, s => some { s with pc := if s.mem (a % 2 ^ w) = 0 then l else s.pc + 1 }
  | jeof l, s => some { s with pc := if s.inp.isEmpty then l else s.pc + 1 }
  | inputLength a, s =>
      some { s with pc := s.pc + 1, mem := setCell w s.mem a s.input.length }
  | inputLoad a b, s =>
      some { s with
        pc := s.pc + 1
        mem := setCell w s.mem a (s.input[s.mem (b % 2 ^ w) % 2 ^ w]?.getD 0) }
  | halt, _ => none
  | read a, s =>
      s.inp.head?.map fun v =>
        { s with pc := s.pc + 1, mem := setCell w s.mem a v, inp := s.inp.tail }
  | write a, s =>
      some { s with pc := s.pc + 1, out := s.out ++ [s.mem (a % 2 ^ w) % 2 ^ w] }

/-- One step of the machine at word length `w`: fetch the instruction
the program counter points at and execute it. The result is `none` if
the machine has halted, which also happens when the program counter has
run past the program. -/
def step (w : ℕ) (p : Program) (s : State) : Option State :=
  p[s.pc]?.bind fun i => i.effect w s

/-- The state after `t` successful transitions at word length `w`, or
`none` if one of those transitions terminates. This auxiliary count does
not include a fetched terminal instruction; `RunsTo` charges that too. -/
def run (w : ℕ) (p : Program) : ℕ → State → Option State
  | 0, s => some s
  | t + 1, s => (step w p s).bind (run w p t)

/-- The initial state on input `x`: program counter zero, all memory
cells zero, the original input array and its sequential tape both `x`,
and the output tape empty. -/
def initState (x : List ℕ) : State where
  pc := 0
  mem := fun _ => 0
  input := x
  inp := x
  out := []

/-- Cost of termination at `s`, when `step w p s = none`: a fetched
terminal instruction costs one, while an out-of-range program counter
costs zero because there is no instruction to execute. -/
def terminalCost (p : Program) (s : State) : ℕ :=
  if s.pc < p.length then 1 else 0

/-- Started on input `x` at word length `w`, the machine executes
exactly `t` instructions and then halts, having written the word `y` to
its output tape. -/
def RunsTo (w : ℕ) (p : Program) (x y : List ℕ) (t : ℕ) : Prop :=
  ∃ (k : ℕ) (s : State), run w p k (initState x) = some s ∧
    step w p s = none ∧ s.out = y ∧ t = k + terminalCost p s

end Lax808846.Ram
end

-- Lax185574.Algorithms
section
namespace Lax185574.Algorithms

open Lax808846.Ram Lax185574.Encoding

/-- An algorithm: a word RAM program, together with the exponent `e`
such that it needs words of `e · log₂ (N + Σ) + O(1)` bits on inputs of
length `N` whose numbers sum to `Σ`. -/
structure Algorithm where
  /-- The program. -/
  program : Program
  /-- The exponent of the word length the algorithm needs. -/
  wordExponent : ℕ

/-- `A.Computes c a b T`: the algorithm `A` computes `b` from `a` in time
`O(T)`, with the constant `c`. Let `x` be the encoding of `a`. At every
word length `w` with `c · (|x| + Σx + 1)^e ≤ 2^w`, where `Σx` is the sum
of the numbers of `x`,
1. every halting run of `A` on `x` outputs the encoding of `b`, and
2. if `c · T + c ≤ 2^w`, then `A` halts on `x` within `c · T + c` steps,
   with the encoding of `b` as output. -/
def Algorithm.Computes {α β : Type*} [Encode α] [Encode β]
    (A : Algorithm) (c : ℕ) (a : α) (b : β) (T : ℝ) : Prop :=
  ∀ w : ℕ, c * ((encode a).length + (encode a).sum + 1) ^ A.wordExponent ≤ 2 ^ w →
    (∀ y t, RunsTo w A.program (encode a) y t → y = encode b) ∧
    ((c : ℝ) * T + c ≤ 2 ^ w →
      ∃ t : ℕ, (t : ℝ) ≤ c * T + c ∧ RunsTo w A.program (encode a) (encode b) t)

end Lax185574.Algorithms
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
namespace Lax185574.PartialGraphs.Rel
end Lax185574.PartialGraphs.Rel

namespace Lax185574.PartialGraphs.PartialGraph.structure
end Lax185574.PartialGraphs.PartialGraph.structure

namespace Lax185574.PartialGraphs.Rel.color
end Lax185574.PartialGraphs.Rel.color

namespace Lax185574.PartialGraphs.Rel.edge
end Lax185574.PartialGraphs.Rel.edge

namespace Lax185574.PartialGraphs.Rel.nonEdge
end Lax185574.PartialGraphs.Rel.nonEdge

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

-- Lax185574.ConstructionSequences
section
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

namespace Lax185574.ConstructionSequences

open Lax185574.PartialGraphs

universe z

variable {V : Type z}

/-- The pairs `P^G Q^G`: distinct vertices, one of color `P` and the
other of color `Q`. -/
def between (G : PartialGraph V) (P Q : ℕ) : SimpleGraph V :=
  SimpleGraph.fromRel fun x y => G.color x = P ∧ G.color y = Q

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

open Lax185574.Encoding

end Lax185574.ConstructionSequences
end

-- Lax185574.DistanceMatrix
section
namespace Lax185574.DistanceMatrix

open Lax185574.PartialGraphs

/-- The distance matrix `D_G`: `D_G(u, v) = dist^G(u, v)`, the distance
in the graph of resolved pairs, and `∞` if there is no path. -/
noncomputable def distMatrix {n : ℕ} (G : PartialGraph (Fin n)) : Fin n → Fin n → ℕ∞ :=
  fun u v => G.resolved.edist u v

end Lax185574.DistanceMatrix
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

/-- The family `(tree_{k,q}(a) : a ∈ V(G))` of the type trees of all
vertices. -/
noncomputable def family {n : ℕ} (G : PartialGraph (Fin n)) (k q : ℕ) : Fin n → TypeTree :=
  fun a => tree G k q ![a]

/-- The largest size of a tree of the family. -/
noncomputable def maxTreeSize {n : ℕ} (G : PartialGraph (Fin n)) (k q : ℕ) : ℕ :=
  Finset.univ.sup fun a : Fin n => wordLength (family G k q a)

end Lax185574.TypeTrees
end

-- Lax185574.ResolveLift
section
namespace Lax185574.ResolveLift

open Lax185574.Encoding Lax185574.Algorithms

open Lax185574.PartialGraphs Lax185574.TypeTrees Lax185574.ConstructionSequences

open Lax185574.DistanceMatrix

open Lax3.DistFO (rhoMinus rhoPlus)

variable {n : ℕ}

/-- `resolve^±_{P,Q}(G)`, positive for `true`. -/
def resolveBy (G : PartialGraph (Fin n)) (s : Bool) (P Q : ℕ) : PartialGraph (Fin n) :=
  if s then resolvePos G P Q else resolveNeg G P Q

/-- The parameter `T`: the largest number of type trees in `G` of
tuples from a ball of radius `ρ⁺(k, q)` in `H`, over all ranks
`(k+i, q−i)` and arities `ℓ ∈ [k+i]`. -/
noncomputable def treeCount (G H : PartialGraph (Fin n)) (k q : ℕ) : ℕ :=
  Finset.univ.sup fun a : Fin n =>
    Set.ncard {τ : TypeTree | ∃ (i ℓ : ℕ) (v : Fin ℓ → Fin n), i ≤ q ∧ 1 ≤ ℓ ∧ ℓ ≤ k + i ∧
      (∀ j, v j ∈ H.ball (rhoPlus k q) a) ∧ τ = tree G (k + i) (q - i) v}

/-- **Resolve lift.** One algorithm computes the partial graph `H` after
a resolve, its distance matrix and the type trees of all vertices in it,
from the partial graph `G` before, its distance matrix, `P`, `Q`, the
sign and its type trees, in time `O(n² · (M + T + 1)^a)`. Each new tree
has size `O((T + 1)^a)`. -/
axiom exists_program_resolveLift :
    ∃ A : Algorithm, ∀ k q : ℕ, ∃ c a : ℕ,
      ∀ (n : ℕ) (G : PartialGraph (Fin n)) (P Q : ℕ) (s : Bool), 1 ≤ k →
        let H := resolveBy G s P Q
        let T := treeCount G H k q
        A.Computes c (G, distMatrix G, P, Q, s, family G k q) (H, distMatrix H, family H k q)
            (n ^ 2 * (maxTreeSize G k q + T + 1) ^ a) ∧
          ∀ b : Fin n, (encode (tree H k q ![b])).length ≤ c * (T + 1) ^ a

end Lax185574.ResolveLift
end
