-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Lean.Elab.Deriving.Basic
import Lean.Elab.Deriving.Util
import Mathlib.Analysis.SpecialFunctions.Log.Basic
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

end Lax552819.Widths
end

-- Lax552819.Algorithms
section
namespace Lax552819.Algorithms
end Lax552819.Algorithms
end

-- Lax552819.ContractionStages
section
namespace Lax552819.ContractionStages

open Lax228581.TwinWidth

abbrev Blocks (V : Type) := Finset (Finset V)

def Partition {V : Type} (P : Blocks V) : Prop :=
  (∀ ⦃A⦄, A ∈ P → A.Nonempty) ∧
  (∀ ⦃A B⦄, A ∈ P → B ∈ P → A ≠ B → Disjoint A B) ∧
    ∀ x, ∃ A ∈ P, x ∈ A

variable {V : Type} [Fintype V] [DecidableEq V]

end Lax552819.ContractionStages
end

-- Lax552819.SparseRounds
section
namespace Lax552819.SparseRounds
end Lax552819.SparseRounds
end

-- Lax552819.MatchingRounds
section
namespace Lax552819.MatchingRounds

open ContractionStages SparseRounds

variable {V X M : Type}

abbrev Arm (X : Type) := X × Fin 3

variable {G : SimpleGraph V}

variable [Fintype V] [DecidableEq V]

end Lax552819.MatchingRounds
end

-- Lax552819.MatchingTables
section
namespace Lax552819.MatchingTables

open Widths Algorithms MatchingRounds SparseRounds Lax434930.PolynomialTime Lax429075.Encoding

structure Table where
  n : ℕ
  m : ℕ
  pos : 0 < n
  cell : Fin (2*m) → Fin (3*n)
  unique : Function.Injective cell

namespace Table

variable (T : Table)

def plate (i : ℕ) : Arm ℕ := (i/3,⟨i%3,by omega⟩)

def slot (m : Fin T.m) (b : Bool) : Fin (2*T.m) :=
  ⟨2*m.val + (if b then 1 else 0),by split <;> omega⟩

def endpt (m : Fin T.m) (b : Bool) : Arm ℕ :=
  plate (T.cell (T.slot m b)).val

def entry (i : ℕ) := if h : i < 2*T.m then (T.cell ⟨i,h⟩).val else 0

def link (x y : ℕ) : Prop :=
  (x < T.n ∧ T.n ≤ y ∧ y < 4*T.n ∧ (y-T.n)/3 = x) ∨
  (T.n ≤ x ∧ x < 4*T.n ∧ 4*T.n ≤ y ∧
    (x-T.n = T.entry (2*(y-4*T.n)) ∨ x-T.n = T.entry (2*(y-4*T.n)+1)))

def graph : Graph where
  n := 4*T.n+T.m
  nonempty := by have := T.pos; omega
  edges := SimpleGraph.fromRel fun x y => T.link x.val y.val

end Table

end Lax552819.MatchingTables
end

-- Lax552819.EntropyCut
section
namespace Lax552819.EntropyCut

open Widths ContractionStages Lax228581.TwinWidth

variable {V : Type} [DecidableEq V]

/-- Entropy in natural units. Empty intersections contribute 0. -/
noncomputable def entropy (U : Finset V) (P : Blocks V) : ℝ :=
  Real.log U.card - (∑ B ∈ P, ((U ∩ B).card : ℝ) * Real.log (U ∩ B).card) / U.card

def ShortWalks (G : SimpleGraph V) (P : Blocks V) (d : ℕ) : Prop :=
  ∀ A ∈ P, ∀ h : ℕ,
    {B | B ∈ P ∧ ∃ a ∈ A, ∃ b ∈ B, ∃ w : G.Walk a b, w.length ≤ h}.ncard ≤ (d+4)^h

end Lax552819.EntropyCut
end

-- Lax552819.RootEntropy
section
namespace Lax552819.RootEntropy

open ContractionStages EntropyCut

variable {V : Type} [DecidableEq V]

structure Sample (V : Type) where
  m : ℕ
  L : ℕ
  large : 128 ≤ m + L
  ratio : 128 * m ≤ L
  points : Finset V
  row : V → Fin (2^m)
  uniform : ∀ i, (points.filter (fun v => row v = i)).card = 2^L

/-- Average entropy of a part conditional on the first string, in nats. -/
noncomputable def conditional (s : Sample V) (P : Blocks V) : ℝ :=
  (∑ i, entropy (s.points.filter (fun v => s.row v = i)) P) / (2:ℝ)^s.m

def Window (s : Sample V) (P : Blocks V) : Prop :=
  s.L * Real.log 2 / 128 < conditional s P ∧ conditional s P ≤ s.L * Real.log 2 / 32

end Lax552819.RootEntropy
end

-- Lax552819.PointWalks
section
namespace Lax552819.PointWalks

open MatchingTables RootEntropy EntropyCut ContractionStages

open scoped Classical

variable (T : Table)

def atEnd (m : Fin T.m) (i : Bool) : Fin T.n :=
  ⟨(T.endpt m i).1,by
    have h := (T.cell (T.slot m i)).isLt
    unfold Table.endpt Table.plate
    simp only
    omega⟩

inductive Trip : Fin T.n → Fin T.n → ℕ → Prop
  | stay (x) : Trip x x 0
  | link (m i) : Trip (atEnd T m i) (atEnd T m (!i)) 1
  | join {x y z a b} : Trip x y a → Trip y z b → Trip x z (a+b)
  | slack {x y a b} : Trip x y a → a ≤ b → Trip x y b

def Small (d : ℕ) (f : Fin T.n → ℕ) : Prop :=
  ∀ x h, {i | ∃ u v, f u = f x ∧ Trip T u v h ∧ f v = i}.ncard ≤ (d+4)^(4*h)

structure Seed where
  m : ℕ
  L : ℕ
  large : 128 ≤ m + L
  ratio : 128*m ≤ L
  root : Fin (2^m) × Fin (2^L) → Fin T.n
  injective : Function.Injective root

noncomputable def average (s : Seed T) (f : Fin T.n → ℕ) : ℝ :=
  (∑ i : Fin (2^s.m), (s.L * Real.log 2 -
    (∑ j : Fin (2^s.L), Real.log ((Finset.univ.filter fun k : Fin (2^s.L) =>
      f (s.root (i,k)) = f (s.root (i,j))).card)) / 2^s.L)) / 2^s.m

def Middle (s : Seed T) (f : Fin T.n → ℕ) : Prop :=
  s.L * Real.log 2 / 128 < average T s f ∧ average T s f ≤ s.L * Real.log 2 / 32

axiom sample (T : Table) (s : Seed T) :
    ∃ u : Sample (Fin T.graph.n), ∀ P, Partition P → Window u P →
      ∀ d, ShortWalks T.graph.edges P d → ∃ f, Small T d f ∧ Middle T s f

end Lax552819.PointWalks
end
