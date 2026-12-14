-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Lean.Elab.Deriving.Basic
import Lean.Elab.Deriving.Util
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Basic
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
import Mathlib.InformationTheory.Hamming
import Mathlib.ModelTheory.Basic
import Mathlib.Order.Lattice.Nat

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

-- Lax552819.GridReduction
section
namespace Lax552819.GridReduction
end Lax552819.GridReduction
end

-- Lax552819.GridSnapshot
section
namespace Lax552819.GridSnapshot

open Widths Lax228581.TwinWidth

structure Markers (G : Graph) (n q : ℕ) where
  cell : Fin n → Fin G.n
  marker : Fin n → Fin G.n
  leaf : Fin n → Fin q → Fin G.n
  cellAdj : ∀ i j, G.edges.Adj (cell i) (marker j) ↔ i = j
  leafAdj : ∀ i j v, G.edges.Adj (marker i) (leaf j v) ↔ i = j

end Lax552819.GridSnapshot
end

-- Lax552819.TupleCycles
section
namespace Lax552819.TupleCycles

abbrev Tuple (K : ℕ) := Fin 8 → Fin K

def cycle {K : ℕ} (hK : 0 < K) (order : Fin (K^8) ≃ Tuple K) (i : ℕ) : Tuple K :=
  order ⟨i % K^8,Nat.mod_lt _ (pow_pos hK _)⟩

end Lax552819.TupleCycles
end

-- Lax552819.LineGadgets
section
namespace Lax552819.LineGadgets

open Widths TupleCycles GridSnapshot

/-- The incidence rules for one row or column, with $g$ intervals
of $h$ cells and $8$ test gates. -/
structure Line (G : Graph) (g h k q : ℕ) (hk : 0 < k) where
  order : Fin ((4*k)^8) ≃ Tuple (4*k)
  word : Fin q → Fin (4*k) → Bool
  segment : Fin g → Fin G.n
  cell : Fin g × Fin h → Fin G.n
  test : Fin 8 → Fin q → Fin G.n
  separated : ∀ a b, a ≠ b → k ≤ hammingDist (word a) (word b)
  testAdj : ∀ e a i, G.edges.Adj (test e a) (segment i) ↔
    word a (cycle (Nat.mul_pos (by decide) hk) order i.val e) = true
  cellAdj : ∀ i j v, G.edges.Adj (segment i) (cell (j,v)) ↔ i = j

end Lax552819.LineGadgets
end

-- Lax552819.GridReadout
section
namespace Lax552819.GridReadout

open Widths GridSnapshot GridReduction LineGadgets

/-- The intersections describe the same cells when read by rows, by
columns, or by the private marker tree. -/
structure Variable (G : Graph) (g h k q : ℕ) (hk : 0 < k) where
  cell : Fin (g*h) × Fin (g*h) → Fin G.n
  rows : Fin (g*h) → Line G g h k q hk
  columns : Fin (g*h) → Line G g h k q hk
  markers : Markers G ((g*h)*(g*h)) q
  rowCell : ∀ i a, (rows i).cell a = cell (i,finProdFinEquiv a)
  colCell : ∀ j a, (columns j).cell a = cell (finProdFinEquiv a,j)
  markerCell : ∀ ij, markers.cell (finProdFinEquiv ij) = cell ij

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

abbrev Port (G : Graph) (q : ℕ) := Fin q → Fin G.n

/-- A standard directed arc is specified by its full adjacency law. -/
structure Standard {G : Graph} {q K : ℕ} (hk : 0 < K) (src dst : Port G q) : Prop where
  injective : Function.Injective dst
  table : ∃ code : Fin q → (Fin K → Bool), Function.Injective code ∧
    ∀ v i, G.edges.Adj (dst v) (src i) ↔ code v ⟨i.val%K,Nat.mod_lt _ hk⟩ = true

/-- Paths record one or more ordinary code arcs. The three acyclic
parts wire the line tests to literals, the clauses to the output,
and the output to every private marker leaf. -/
structure Wiring (G : Graph) (g h k q p n m : ℕ) (hk : 0 < k) (F : Formula n m) where
  grids : Fin n → Variable G g h k q hk
  literal : Fin n → Bool → Port G q
  clause : Fin m → Fin q ↪ Fin G.n
  output : Fin q ↪ Fin G.n
  triple : Fin q ↪ (Fin 3 → Fin p)
  code : Fin p ↪ (Fin (4*k) → Bool)
  clauseAdj : ∀ c j v i, G.edges.Adj (clause c v) (literal (F.variableAt c j) (F.sign c j) i) ↔
    code (triple v j) ⟨i.val%(4*k),Nat.mod_lt _ (Nat.mul_pos (by decide : 0 < 4) hk)⟩ = true
  rowPath : ∀ x i e, Relation.TransGen (Standard (Nat.mul_pos (by decide : 0 < 4) hk))
    ((grids x).rows i |>.test e) (literal x true)
  colPath : ∀ x i e, Relation.TransGen (Standard (Nat.mul_pos (by decide : 0 < 4) hk))
    ((grids x).columns i |>.test e) (literal x false)
  clausePath : ∀ c, Relation.TransGen (Standard (Nat.mul_pos (by decide : 0 < 4) hk)) (clause c) output
  markerPath : ∀ x i, Relation.TransGen (Standard (Nat.mul_pos (by decide : 0 < 4) hk)) output ((grids x).markers.leaf i)

end Lax552819.GridCircuit
end
