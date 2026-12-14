-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Lean.Elab.Deriving.Basic
import Lean.Elab.Deriving.Util
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Connectivity.Connected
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
import Mathlib.ModelTheory.Basic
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
namespace Lax552819
end Lax552819
end

-- Lax552819.GridCounting
section
namespace Lax552819
end Lax552819
end

-- Lax552819.GroupBalls
section
namespace Lax552819.GroupBalls

variable {U I : Type}

def ball (H : SimpleGraph I) (a : I) (r : ℕ) := {b | ∃w : H.Walk a b,w.length≤r}

end Lax552819.GroupBalls
end

-- Lax552819.RestorationBalls
section
namespace Lax552819.RestorationBalls

open GroupBalls

variable {C E : Type} {L r : ℕ}

abbrev Vertex (C E : Type) (L : ℕ):=C⊕(E×Fin L)

variable (G : SimpleGraph C) (s t : E→C)

def edge (G : SimpleGraph C) (s t : E→C) : Vertex C E L→Vertex C E L→Prop
  | .inl x,.inl y=>G.Adj x y
  | .inl x,.inr (e,j) | .inr (e,j),.inl x=>(x=s e ∧ j.val=0) ∨ (x=t e ∧ j.val+1=L)
  | .inr (e,i),.inr (f,j)=>e=f ∧ i.val ≤ j.val+1 ∧ j.val ≤ i.val+1

end Lax552819.RestorationBalls
end

-- Lax552819.InputArms
section
namespace Lax552819.InputArms

open Lax552819 GroupBalls RestorationBalls

variable {C E U:Type} {L:ℕ}

variable (G:SimpleGraph C) (s t:E→C) (K:SimpleGraph (Vertex C E L))

variable (edges:∀a b,K.Adj a b→edge G s t a b)

variable [Fintype C] [Fintype E] [DecidableEq C] [DecidableEq E] [DecidableEq U]

include edges in
axiom linear (H:SimpleGraph U) (tag:U→Vertex C E L) (cell:Vertex C E L→Finset U) (major:C→Prop)
    (r m d b A T B:ℕ) (hm:0<m) (space:2*r+1<L) (tip:Fin L) (endAt:tip.val+1=L)
    (neighbors:C→Finset C) (ends:C→Finset (E×Fin L)) (isolated:∀h,major h→∀v,¬G.Adj h v)
    (small:∀c,¬major c→(neighbors c).card≤d) (few:∀c,¬major c→(ends c).card≤b)
    (inside:∀a c,¬major a→¬major c→G.Adj a c→c∈neighbors a)
    (endpoints:∀a e j,¬major a→((a=s e ∧ j.val=0) ∨ (a=t e ∧ j.val+1=L))→(e,j)∈ends a)
    (step:∀x y,H.Adj x y → (tag x=tag y ∨ K.Adj (tag x) (tag y)) ∧ y∈cell (tag y))
    (size:∀i,(cell i).card≤A*m)
    (finished:C→Finset E) (extra:C→Finset (Vertex C E L))
    (atNode:∀h,major h→∀e∈finished h,t e=h)
    (counts:∀h,major h→(finished h).card≤m ∧ (extra h).card≤B)
    (arms:∀h,major h→∀z,z=.inl h ∨ K.Adj (.inl h) z →
      (∃e∈finished h,z=.inr (e,tip)) ∨ z∈extra h)
    (thin:∀h,major h→∀e∈finished h,∀j:Fin L,tip.val≤ j.val+r→(cell (.inr (e,j))).card≤T) (u:U):
    (ball H u r).ncard≤(1+(A+T+B*A)*(∑j∈Finset.range (r+1),(max (d+b) 5)^j))*m

end Lax552819.InputArms
end
