-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Lean.Elab.Deriving.Basic
import Lean.Elab.Deriving.Util
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Walk.Basic
import Mathlib.Data.ENat.Basic
import Mathlib.Data.ENat.Lattice
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Finset.Sort
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.List.Basic
import Mathlib.Data.List.Lex
import Mathlib.Data.Nat.Notation
import Mathlib.Data.Rat.Defs
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Card
import Mathlib.Data.Setoid.Basic
import Mathlib.Logic.Embedding.Basic
import Mathlib.ModelTheory.Basic
import Mathlib.ModelTheory.Graph
import Mathlib.ModelTheory.Satisfiability
import Mathlib.ModelTheory.Semantics
import Mathlib.Order.Lattice.Nat

-- Lax185574.Encoding
section
namespace Lax185574.Encoding

universe u

/-- An encoding of the values of `α` as lists of natural numbers. -/
class Encode (α : Type u) where
  /-- The list of numbers encoding a value. -/
  encode : α → List ℕ

export Encode (encode)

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

/-- The graph `G` as a mathlib `SimpleGraph` on its vertices
`0, 1, …, n - 1`, with the same adjacency. -/
def Graph.toSimpleGraph (G : Graph) : SimpleGraph (Fin G.n) where
  Adj := G.Adj
  symm := ⟨G.symm⟩
  loopless := ⟨G.loopless⟩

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

-- Lax185574.Partitions
section
namespace Lax185574.Partitions

open Lax185574.Encoding

universe z

variable {V : Type z}

/-- `|X/𝒫|`: the number of parts of `P` that meet `X`. -/
noncomputable def partCount (P : Setoid V) (X : Set V) : ℕ :=
  (Quotient.mk P '' X).ncard

/-- The parts of a partition of `Fin n`, as a finite set of finite
sets. -/
noncomputable def parts {n : ℕ} (P : Setoid (Fin n)) : Finset (Finset (Fin n)) :=
  open Classical in Finset.univ.image fun v => Finset.univ.filter fun u => P u v

/-- A partition of `Fin n` is encoded by the finite set of its parts.
A setoid is a relation, so the encoding is not derived. -/
noncomputable instance {n : ℕ} : Encode (Setoid (Fin n)) where
  encode P := encode (parts P)

end Lax185574.Partitions
end

-- Lax185574.Flips
section
namespace Lax185574.Flips
end Lax185574.Flips
end

-- Lax185574.Chains
section
namespace Lax185574.Chains
end Lax185574.Chains
end

-- Lax710763.Transductions
section
namespace Lax710763.Transductions.Transduction
end Lax710763.Transductions.Transduction

namespace Lax710763.Transductions

open FirstOrder

universe u v u' v'

/-- The relation symbols of the color language: `k` unary predicates. -/
inductive ColorRel (k : ℕ) : ℕ → Type
  | color (i : Fin k) : ColorRel k 1

/-- The language consisting of `k` unary color predicates and nothing
else. -/
def colorLanguage (k : ℕ) : Language :=
  ⟨fun _ => Empty, ColorRel k⟩
  deriving Language.IsRelational

/-- The language `L` expanded by `k` unary color predicates. -/
abbrev withColors (L : Language.{u, v}) (k : ℕ) : Language :=
  L.sum (colorLanguage k)

/-- The color sets `colors` as a structure of the color language:
`.color i` holds of the elements of `colors i`. -/
@[implicit_reducible]
def colorStructure {M : Type*} {k : ℕ} (colors : Fin k → Set M) :
    (colorLanguage k).Structure M where
  RelMap | .color i => fun x => x 0 ∈ colors i

end Lax710763.Transductions
end

-- Lax185574.Colorings
section
namespace Lax185574.Colorings

open FirstOrder FirstOrder.Language Lax710763.Transductions

universe z

variable {V : Type z}

/-- The expansion `G⁺` of the graph `G` by the color sets `colors`. -/
@[implicit_reducible]
def expansion (G : SimpleGraph V) {c : ℕ} (colors : Fin c → Set V) :
    (withColors Language.graph c).Structure V :=
  @Language.sumStructure _ _ V G.structure (colorStructure colors)

end Lax185574.Colorings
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

end

end Lax185574.FirstOrderTypes
end

-- Lax185574.GraphBalls
section
namespace Lax185574.GraphBalls

open Lax185574.GaifmanGraph

universe u

variable {V : Type u}

/-- `Ball^G_r[C]`: the vertices within distance `r` of some vertex of
`C`. -/
def graphBall (G : SimpleGraph V) (r : ℕ) (C : Set V) : Set V :=
  {w | ∃ c ∈ C, WithinDist G r c w}

end Lax185574.GraphBalls
end

-- Lax185574.MergeSequences
section
namespace Lax185574.MergeSequences

open Lax185574.Partitions Lax185574.GraphBalls

universe z

variable {V : Type z}

/-- `P` is homogeneous modulo `R`: for every pair of parts `𝒫(a)`,
`𝒫(b)`, the pairs of distinct vertices between them that are not in
`R` are all edges of `G`, or all non-edges of `G`. -/
def HomogeneousModulo (G : SimpleGraph V) (P : Setoid V) (R : SimpleGraph V) : Prop :=
  ∀ a b : V,
    (∀ x y : V, P x a → P y b → x ≠ y → ¬ R.Adj x y → G.Adj x y) ∨
      (∀ x y : V, P x a → P y b → x ≠ y → ¬ R.Adj x y → ¬ G.Adj x y)

/-- `ms` is a merge sequence of `G`: it starts with the partition into
singletons and ends with the partition with one part, the partitions
get coarser and the relations grow, and every partition is homogeneous
modulo its relation. -/
def IsMergeSequence (G : SimpleGraph V) (ms : List (Setoid V × SimpleGraph V)) : Prop :=
  ∃ h : ms ≠ [],
    (ms.head h).1 = ⊥ ∧ (ms.getLast h).1 = ⊤ ∧
    (∀ (t : ℕ) (ht : t + 1 < ms.length), ms[t].1 ≤ ms[t + 1].1 ∧ ms[t].2 ≤ ms[t + 1].2) ∧
    ∀ (t : ℕ) (ht : t < ms.length), HomogeneousModulo G ms[t].1 ms[t].2

/-- The radius-`r` width of the merge sequence `ms`: the largest number
of parts of `𝒫_t` that meet a ball of radius `r` in `R_{t+1}`. -/
noncomputable def mergeWidth (r : ℕ) (ms : List (Setoid V × SimpleGraph V)) : ℕ :=
  sSup {K | ∃ (t : ℕ) (ht : t + 1 < ms.length) (v : V),
    K = partCount ms[t].1 (graphBall ms[t + 1].2 r {v})}

end Lax185574.MergeSequences
end

-- Lax199508.GraphClasses
section
namespace Lax199508
end Lax199508

namespace Lax199508.GraphClasses
end Lax199508.GraphClasses
end

-- Lax199508.NeighborhoodComplexity
section
namespace Lax199508.NeighborhoodComplexity
end Lax199508.NeighborhoodComplexity
end

-- Lax185574.VCDimension
section
namespace Lax185574
end Lax185574

namespace Lax185574.VCDimension
end Lax185574.VCDimension
end

-- Lax185574.BetterMergeSequences
section
namespace Lax185574.BetterMergeSequences

open FirstOrder FirstOrder.Language Lax710763.Transductions

open Lax185574.Graphs Lax185574.Algorithms

open Lax185574.Partitions Lax185574.MergeSequences Lax185574.Chains

open Lax185574.VCDimension Lax185574.Colorings Lax185574.FirstOrderTypes

universe z

variable {V : Type z}

/-- The stages of the merge sequence `ms` are definable by the formulas
`φeq` and `φR`: for every stage there are two color sets such that, in
the expansion of `G` by them, `φeq` defines the equivalence relation of
the partition and `φR` defines the relation of the stage. -/
def StagesDefinable (G : SimpleGraph V) (ms : List (Setoid V × SimpleGraph V))
    (φeq φR : (withColors Language.graph 2).Formula (Fin 2)) : Prop :=
  ∀ (t : ℕ) (ht : t < ms.length), ∃ colors : Fin 2 → Set V, ∀ x : Fin 2 → V,
    (@Formula.Realize _ V (expansion G colors) _ φeq x ↔ ms[t].1 (x 0) (x 1)) ∧
      (@Formula.Realize _ V (expansion G colors) _ φR x ↔ ms[t].2.Adj (x 0) (x 1))

end Lax185574.BetterMergeSequences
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

/-- One step of a construction sequence. -/
inductive Step
  /-- `merge_{P,Q}`. -/
  | merge (P Q : ℕ)
  /-- `resolve⁺_{P,Q}`. -/
  | resolvePos (P Q : ℕ)
  /-- `resolve⁻_{P,Q}`. -/
  | resolveNeg (P Q : ℕ)

-- Invoke the original deriving handler without a separate module import.
run_cmd do
  unless ← _root_.Lax185574.Encoding.mkEncodeHandler #[``_root_.Lax185574.ConstructionSequences.Step] do
    throwError "Dependency cone: deriving handler declined the target types"

/-- The partial graph obtained by applying a step. -/
def apply (G : PartialGraph V) : Step → PartialGraph V
  | .merge P Q => merge G P Q
  | .resolvePos P Q => resolvePos G P Q
  | .resolveNeg P Q => resolveNeg G P Q

/-- The partial graph with no resolved pairs and the given colors. -/
def unresolved (color : V → ℕ) : PartialGraph V where
  edge := ⊥
  nonEdge := ⊥
  disjoint := disjoint_bot_left
  color := color

/-- A construction script on `Fin n`: the colors of the initial partial
graph, which has no resolved pairs, and the steps. -/
structure Script (n : ℕ) where
  /-- The colors of the initial partial graph. -/
  colors : Fin n → ℕ
  /-- The steps, in order. -/
  steps : List Step

-- Invoke the original deriving handler without a separate module import.
run_cmd do
  unless ← _root_.Lax185574.Encoding.mkEncodeHandler #[``_root_.Lax185574.ConstructionSequences.Script] do
    throwError "Dependency cone: deriving handler declined the target types"

/-- The sequence produced by a script: the initial partial graph
followed by the results of the steps. -/
def Script.run {n : ℕ} (σ : Script n) : List (PartialGraph (Fin n)) :=
  σ.steps.scanl apply (unresolved σ.colors)

/-- Every number in the encoding of the script `σ` is at most the
length of the encoding plus `n`. This holds when the colors of the
initial partial graph and of the steps are vertices. It lets an
algorithm pass the script on to another one, whose word length depends
on the numbers of its input. -/
def Script.HasSmallNumbers {n : ℕ} (σ : Script n) : Prop :=
  ∀ v ∈ encode σ, v ≤ (encode σ).length + n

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

-- Lax185574.LocalDefinability
section
namespace Lax185574.LocalDefinability

open FirstOrder FirstOrder.Language

open Lax185574.PartialGraphs Lax185574.FirstOrderTypes Lax185574.Colorings

open Lax710763.Transductions

universe u v z

variable {V : Type z}

/-- The induced partial graph `H[B]` is definable in the structure on
`V` by formulas of quantifier rank at most `q₀` with parameters from
`S`. -/
def DefinableIn {L : Language.{u, v}} [L.Structure V] (q₀ : ℕ) (S : Set V)
    (H : PartialGraph V) (B : Set V) : Prop :=
  ∀ {k : ℕ} (R : PartialGraphs.language.Relations k),
    ∃ φ : L.Formula (Fin k ⊕ S), quantifierRank φ ≤ q₀ ∧
      ∀ x : Fin k → V,
        φ.Realize (Sum.elim x Subtype.val) ↔
          (∀ i, x i ∈ B) ∧ @Structure.RelMap _ V H.structure k R x

/-- The sequence `s` is radius-`r` definable in the graph `G` with `c`
unary predicates, `s'` parameters and quantifier rank `q₀`: for every
step `t` and vertex `v`, the induced partial graph
`s[t][Ball^{s[t+1]}_r(v)]` is definable in some expansion of `G` by `c`
unary predicates, by formulas of quantifier rank at most `q₀` with at
most `s'` parameters. -/
def IsRadiusDefinable (G : SimpleGraph V) (s : List (PartialGraph V))
    (r c s' q₀ : ℕ) : Prop :=
  ∀ (t : ℕ) (ht : t + 1 < s.length) (v : V),
    ∃ (colors : Fin c → Set V) (S : Finset V), S.card ≤ s' ∧
      @DefinableIn V (withColors Language.graph c) (expansion G colors) q₀ S
        s[t] (s[t + 1].ball r v)

end Lax185574.LocalDefinability
end

-- Lax185574.MergeToConstruction
section
namespace Lax185574.MergeToConstruction

open FirstOrder FirstOrder.Language Lax710763.Transductions

open Lax185574.Graphs Lax185574.Algorithms

open Lax185574.Partitions Lax185574.MergeSequences Lax185574.BetterMergeSequences

open Lax185574.ConstructionSequences Lax185574.ConstructionWidth

open Lax185574.LocalDefinability Lax185574.FirstOrderTypes

/-- **Merge sequences to construction sequences.** One algorithm
converts a merge sequence of length `ℓ` of a graph into a construction
sequence of the same graph, given by its script, in time
`O((ℓ+1) · (n+1)²)`. For every `r ≥ 1`, the construction sequence has
radius-`r` width at most `max 1 w_r`, where `w_r` is the radius-`r`
width of the merge sequence, and length at most `K · (n+1) · (w₁+1)`. If
two formulas of quantifier rank at most `5` define the stages, it is
radius-`r` definable with `2ℓ+1` predicates, `max 1 w_r` parameters and
rank `7`. -/
axiom exists_constructionSequence_of_mergeSequence :
    ∃ (A : Algorithm) (c K : ℕ) (script : (G : Graph) →
        List (Setoid (Fin G.n) × SimpleGraph (Fin G.n)) → Script G.n),
      ∀ (G : Graph) (ms : List (Setoid (Fin G.n) × SimpleGraph (Fin G.n))),
        IsMergeSequence G.toSimpleGraph ms →
          let σ := script G ms
          IsConstructionSequence G.toSimpleGraph σ.run ∧ σ.HasSmallNumbers ∧
          σ.run.length ≤ K * (G.n + 1) * (mergeWidth 1 ms + 1) ∧
          (∀ r : ℕ, 1 ≤ r →
            constructionWidth r σ.run ≤ max 1 (mergeWidth r ms) ∧
            ((∃ φeq φR : (withColors Language.graph 2).Formula (Fin 2),
                quantifierRank φeq ≤ 5 ∧ quantifierRank φR ≤ 5 ∧
                  StagesDefinable G.toSimpleGraph ms φeq φR) →
              IsRadiusDefinable G.toSimpleGraph σ.run r (2 * ms.length + 1)
                (max 1 (mergeWidth r ms)) 7)) ∧
          A.Computes c (G, ms) σ ((ms.length + 1) * (G.n + 1) ^ 2)

end Lax185574.MergeToConstruction
end
