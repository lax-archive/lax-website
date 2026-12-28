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

-- Lax434930.PolynomialTime
section
namespace Lax434930.PolynomialTime

/-- A finite binary string. -/
abbrev Word := List Bool

/-- A language of finite binary strings. -/
abbrev Language := Set Word

end Lax434930.PolynomialTime
end

-- Lax429075.CNF
section
namespace Lax429075.CNF

structure Literal where
  index : ℕ
  positive : Bool
  deriving DecidableEq

abbrev Clause := List Literal

abbrev Formula := List Clause

abbrev Assignment := ℕ → Bool

def Literal.eval (l : Literal) (ρ : Assignment) : Bool :=
  if l.positive then ρ l.index else !(ρ l.index)

def eval (F : Formula) (ρ : Assignment) : Bool :=
  F.all fun C => C.any fun l => l.eval ρ

def Satisfiable (F : Formula) : Prop := ∃ ρ, eval F ρ = true

end Lax429075.CNF
end

-- Lax429075.Encoding
section
namespace Lax429075.Encoding

open CNF Lax434930.PolynomialTime

def encodeList {α : Type} (encode : α → Word) : List α → Word
  | [] => [false]
  | a :: as => true :: (encode a ++ encodeList encode as)

def encodeNat (n : ℕ) : Word := List.replicate n true ++ [false]

def encodeLiteral (l : Literal) : Word := encodeNat l.index ++ [l.positive]

def encodeClause : Clause → Word := encodeList encodeLiteral

def encodeCNF : Formula → Word := encodeList encodeClause

end Lax429075.Encoding
end

-- Lax434930.Certificates
section
namespace Lax434930.Certificates
end Lax434930.Certificates
end

-- Lax429075.Satisfiability
section
namespace Lax429075.Satisfiability

open CNF Encoding Lax434930.PolynomialTime Lax434930.Certificates

def SAT : Language := {w | ∃ F, encodeCNF F = w ∧ Satisfiable F}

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

-- Lax552819.Widths
section
namespace Lax552819.Widths
end Lax552819.Widths
end

-- Lax552819.Algorithms
section
namespace Lax552819.Algorithms

open Widths Lax434930.PolynomialTime Lax434930.NondeterministicPolynomialTime Lax429075.Encoding

abbrev Poly {X Y : Type} (input : X → Word) (output : Y → Word) (f : X → Y) :=
  Nonempty (Turing.TM2ComputableInPolyTime input output f)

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

def Evaluates (X : C.Choice) (f : C.G → Prop) := ∀ g, f g ↔
  if C.isOr g then ∃ e, C.target e = g ∧ C.value X f (C.source e)
  else ∀ e, C.target e = g → C.value X f (C.source e)

def Accepts (X : C.Choice) := ∃ f, C.Evaluates X f ∧ f C.output

def cost (X : C.Choice) := ∑ i, (X i).card

def number : C.Variable → ℕ
  | .inl a => (finProdFinEquiv a).val
  | .inr g => C.inputs + g.val

def bits : Word :=
  encodeNat C.lists ++ encodeNat C.arity ++ encodeNat C.gates ++ encodeNat C.wires ++
  encodeNat C.output.val ++ (List.ofFn fun g => [C.isOr g]).flatten ++
  (List.ofFn fun e => encodeNat (C.number (C.source e)) ++ encodeNat (C.target e).val).flatten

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

-- Lax552819.GridCircuit
section
namespace Lax552819.GridCircuit
end Lax552819.GridCircuit
end

-- Lax552819.GridNormal
section
namespace Lax552819.GridNormal

open GridCircuit Lax434930.PolynomialTime

def nvars (x : Word) := (x.length+1)+(x.length+2)+3

end Lax552819.GridNormal
end

-- Lax552819.Grouped
section
namespace Lax552819.Grouped

open MCP Algorithms CircuitAccess GridNormal Lax434930.PolynomialTime Lax429075.Satisfiability

structure Bounds (C : Circuit) (T M : ℕ) (yes : Prop) : Prop where
  size : C.size ≤ M^(T^3+50*T^2)
  sat : yes → ∃ X, C.Accepts X ∧ ∀ i, (X i).card = 1
  unsat : ¬yes → ∀ X, C.Accepts X → M^(T^3+3) * C.lists < C.cost X

axiom grouped (T : ℕ) (hT : 10 ≤ T) (M : Word → ℕ)
    (hb : ∀ x, nvars x + T + 100 ≤ M x) (time : Time M) :
  ∃ C : Word → Circuit, Regular C ∧ Poly id Circuit.bits C ∧
    ∀ x, Bounds (C x) T (M x) (x ∈ SAT)

end Lax552819.Grouped
end
