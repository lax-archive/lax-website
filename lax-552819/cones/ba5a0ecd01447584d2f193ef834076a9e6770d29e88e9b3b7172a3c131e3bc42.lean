-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Lean.Elab.Deriving.Basic
import Lean.Elab.Deriving.Util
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
import Mathlib.InformationTheory.Hamming
import Mathlib.ModelTheory.Basic
import Mathlib.Order.Lattice.Nat
import Mathlib.Tactic.DeriveFintype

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

end Lax228581.TwinWidth
end

-- Lax552819.Widths
section
namespace Lax552819.Widths
end Lax552819.Widths
end

-- Lax552819.GridReduction
section
namespace Lax552819.GridReduction
end Lax552819.GridReduction
end

-- Lax552819.TupleCycles
section
namespace Lax552819.TupleCycles

abbrev Tuple (K : ℕ) := Fin 8 → Fin K

def cycle {K : ℕ} (hK : 0 < K) (order : Fin (K^8) ≃ Tuple K) (i : ℕ) : Tuple K :=
  order ⟨i % K^8,Nat.mod_lt _ (pow_pos hK _)⟩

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

def groups (H : ℕ) := H*H

def side (H : ℕ) := groups H*H

inductive Gate (H n m : ℕ)
  | test (x : Fin n) (sign : Bool) (i : Fin (side H)) (e : Fin 8)
  | aggregate (x : Fin n) (sign : Bool) (depth : Fin 4) (i : Fin (side H))
  | clause (c : Fin m)
  | output
  | tree (x : Fin n) (depth : Fin 7) (i j : Fin (side H))
  deriving DecidableEq, Fintype

inductive Vertex (H q n m : ℕ)
  | state (gate : Gate H n m) (index : Fin q)
  | cell (x : Fin n) (i j : Fin (side H))
  | marker (x : Fin n) (i j : Fin (side H))
  | segment (x : Fin n) (sign : Bool) (line : Fin (side H)) (interval : Fin (groups H))
  deriving DecidableEq, Fintype

def quotient {s : ℕ} (i : Fin s) (r : ℕ) : Fin s := ⟨i.val/r, (Nat.div_le_self ..).trans_lt i.isLt⟩

def first {H : ℕ} (pos : 0 < H) : Fin (side H) := ⟨0,by unfold side groups; positivity⟩

def agg {H n m : ℕ} (pos : 0 < H) (x : Fin n) (b : Bool) (i : Fin (side H)) (d : Fin 4) : Gate H n m :=
  .aggregate x b d (if d.val = 3 then first pos else quotient i (H^d.val))

def root {H n m : ℕ} (pos : 0 < H) (x : Fin n) (b : Bool) : Gate H n m :=
  .aggregate x b 3 (first pos)

def markerNode {H n m : ℕ} (x : Fin n) (ij : Fin (side H) × Fin (side H)) (d : Fin 7) : Gate H n m :=
  .tree x d (quotient ij.1 (H^((6-d.val)/2))) (quotient ij.2 (H^((7-d.val)/2)))

inductive Arc {H n m : ℕ} (pos : 0 < H) : Gate H n m → Gate H n m → Prop
  | test (x b i e) : Arc pos (.test x b i e) (agg pos x b i 0)
  | up (x b i) (d : Fin 3) : Arc pos (agg pos x b i d.castSucc) (agg pos x b i d.succ)
  | output (c) : Arc pos (.clause c) .output
  | tree (x ij) : Arc pos .output (markerNode x ij 0)
  | down (x ij) (d : Fin 6) : Arc pos (markerNode x ij d.castSucc) (markerNode x ij d.succ)

/-- The adjacency table only reads these functions. Code separation and
injectivity enter in the proofs about the resulting graph. -/
structure Tables (k p q : ℕ) where
  full : Fin q → Fin (4*k) → Bool
  partialCode : Fin p → Fin (4*k) → Bool
  triple : Fin q → Fin 3 → Fin p
  order : Fin ((4*k)^8) ≃ Tuple (4*k)

def gateRel {H n m k p q : ℕ} (pos : 0 < H) (hk : 0 < k) (C : Tables k p q) (F : Formula n m)
    (a : Gate H n m) (u : Fin q) (b : Gate H n m) (v : Fin q) : Prop :=
  let j : Fin (4*k) := ⟨u.val%(4*k),Nat.mod_lt _ (Nat.mul_pos (by decide) hk)⟩
  (Arc pos a b ∧ C.full v j = true) ∨ ∃ c e, a = root pos (F.variableAt c e) (F.sign c e) ∧
    b = .clause c ∧ C.partialCode (C.triple v e) j = true

def intervalOf {H : ℕ} (i : Fin (side H)) : Fin (groups H) := (finProdFinEquiv.symm i : Fin (groups H) × Fin H).1

def relation {H n m k p q : ℕ} (pos : 0 < H) (hk : 0 < k) (C : Tables k p q) (F : Formula n m) :
    Vertex H q n m → Vertex H q n m → Prop
  | .state a u, .state b v => gateRel pos hk C F a u b v
  | .state (.test x b i e) v, .segment y f j r => x=y ∧ b=f ∧ i=j ∧ C.full v (cycle (Nat.mul_pos (by decide) hk) C.order r.val e) = true
  | .cell x i j, .segment y b t r => x=y ∧ (if b then i = t ∧ intervalOf j = r else j = t ∧ intervalOf i = r)
  | .cell x i j, .marker y a b => x=y ∧ i=a ∧ j=b
  | .marker x i j, .state gate _ => gate = markerNode x (i,j) 6
  | _, _ => False

end Lax552819.GridPhysical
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

-- Lax552819.GridStrips
section
namespace Lax552819.GridStrips

open GridPhysical GridCircuit ContractionStages

abbrev V (H q n m : ℕ) := Vertex H q n m

def isCell {H q n m : ℕ} : V H q n m → Bool
  | .cell .. => true
  | _ => false

def color {H q n m : ℕ} (a : Fin n → Bool) (v : V H q n m) :
    V H q n m ⊕ (Fin n × Bool × Fin (side H) × Fin (groups H)) :=
  match v with
  | .cell x i j => .inr (x,if a x then (true,i,intervalOf j) else (false,j,intervalOf i))
  | v => .inl v

def bag {U X : Type} [Fintype U] [DecidableEq X] (c : U → X) (v : U) := Finset.univ.filter (fun w => c w=c v)

def parts {U X : Type} [Fintype U] [DecidableEq U] [DecidableEq X] (c : U → X) := Finset.univ.image (bag c)

def native {H n m k p q : ℕ} (pH : 0<H) (hk : 0<k) (C : Tables k p q) (F : Formula n m) :=
  SimpleGraph.fromRel (relation pH hk C F)

variable {H q n m k p : ℕ} (pH : 0<H) (hk : 0<k) (C : Tables k p q) (F : Formula n m)

end Lax552819.GridStrips
end

-- Lax552819.GridBundles
section
set_option synthInstance.maxSize 256

namespace Lax552819.GridBundles

open GridPhysical GridStrips

abbrev StripKey (H q n m : ℕ) := V H q n m ⊕ (Fin n × Bool × Fin (side H) × Fin (groups H))

abbrev SegKey (H n : ℕ) := Fin n × Bool × Fin (side H) × Fin H × ℕ

def largeGroup {H : ℕ} (r : Fin (groups H)) := (finProdFinEquiv.symm r : Fin H × Fin H).1

def pack {H q n m : ℕ} (a : Fin n → Bool) (K : ℕ) : StripKey H q n m → StripKey H q n m ⊕ SegKey H n
  | .inl (.segment x b i r) => if b = a x then .inr (x,b,i,largeGroup r,r.val%(K^8))
    else .inl (.inl (.segment x b i r))
  | c => .inl c

def grouped {H q n m : ℕ} (a : Fin n → Bool) (K : ℕ) (v : V H q n m) := pack a K (color a v)

open GridCircuit ContractionStages Lax228581.TwinWidth

variable {H q n m k p : ℕ} (a : Fin n → Bool)
  (pH : 0<H) (hk : 0<k) (C : Tables k p q) (F : Formula n m)

end Lax552819.GridBundles
end

-- Lax552819.GridGateStates
section
namespace Lax552819.GridGateStates

open GridPhysical GridCircuit GridStrips ContractionStages

inductive Bin (q K p : ℕ)
  | initial (u : Fin q)
  | plain (j : Fin K)
  | tuple (j : Fin K) (rest : Fin 2 → Fin p)
  deriving DecidableEq

def index {q k : ℕ} (hk : 0<k) (u : Fin q) : Fin (4*k) :=
  ⟨u.val%(4*k),Nat.mod_lt _ (Nat.mul_pos (by decide) hk)⟩

def paint {H n m q k p : ℕ} (hk : 0<k) (C : Tables k p q) (skip : Fin m→Fin 3)
    (lit : Gate H n m→Bool) (g : Gate H n m) (u : Fin q) : Bin q (4*k) p :=
  if lit g then
    match g with
    | .clause c => .tuple (index hk u) (fun j => C.triple u ((skip c).succAbove j))
    | _ => .plain (index hk u)
  else .initial u

def triggered {H n m : ℕ} (a : Fin n→Bool) : Gate H n m → Bool
  | .test x b .. | .aggregate x b .. => b=a x
  | _ => true

def key {H n m q k p : ℕ} (hk : 0<k) (C : Tables k p q) (skip : Fin m→Fin 3)
    (lit : Gate H n m→Bool) (z : Gate H n m × Fin q) := (z.1,paint hk C skip lit z.1 z.2)

def gateBudget (H n m K p : ℕ) := (2*H+3*n+m+10)*K + m*K*p^2

open Lax552819.ContractionStages

variable {H n m k p q : ℕ} (hH : 0<H) (hk : 0<k) (C : Tables k p q) (F : Formula n m)
  (skip : Fin m → Fin 3)

end Lax552819.GridGateStates
end

-- Lax552819.GridGateWorld
section
set_option synthInstance.maxSize 1024

namespace Lax552819.GridGateWorld

open GridPhysical GridStrips GridCircuit GridGateStates

inductive Outside (H n : ℕ)
  | cell (x : Fin n) (i j : Fin (side H))
  | marker (x : Fin n) (i j : Fin (side H))
  | segment (x : Fin n) (b : Bool) (i : Fin (side H)) (r : Fin (groups H))
  deriving DecidableEq,Fintype

def outer {H n m q : ℕ} : Outside H n → V H q n m
  | .cell x i j => .cell x i j
  | .marker x i j => .marker x i j
  | .segment x b i r => .segment x b i r

def split (H q n m : ℕ) : V H q n m ≃ (Gate H n m × Fin q) ⊕ Outside H n where
  toFun
    | .state g u => .inl (g,u)
    | .cell x i j => .inr (.cell x i j)
    | .marker x i j => .inr (.marker x i j)
    | .segment x b i r => .inr (.segment x b i r)
  invFun
    | .inl (g,u) => .state g u
    | .inr z => outer z
  left_inv v := by cases v <;> rfl
  right_inv := by rintro (⟨g,s⟩|v); rfl; cases v <;> rfl

def outsideKey {H q n m : ℕ} (a : Fin n→Bool) (K : ℕ) (v : Outside H n) :=
  GridBundles.grouped (q:=q) (m:=m) a K (outer v)

def joint {H q n m k p : ℕ} (hk : 0<k) (C : Tables k p q) (a : Fin n→Bool) (skip : Fin m→Fin 3)
    (on : Gate H n m→Bool) (v : V H q n m) :=
  Sum.map (GridGateStates.key hk C skip on) (outsideKey (q:=q) (m:=m) a (4*k)) (split H q n m v)

open ContractionStages GridBundles

variable {H n m k p q : ℕ} (hH : 0<H) (hk : 0<k) (C : Tables k p q) (F : Formula n m)
  (a : Fin n→Bool) (skip : Fin m→Fin 3)

end Lax552819.GridGateWorld
end

-- Lax552819.GridLate
section
namespace Lax552819.GridLate

open GridPhysical GridStrips GridCircuit

inductive Shape
  | test (b : Bool) (e : Fin 8)
  | aggregate (b : Bool) (d : Fin 4)
  | clause | output
  | tree (d : Fin 7)
  | cell | marker
  | segment (b : Bool)
  deriving DecidableEq,Fintype

abbrev Digit := Bool × Fin 3

def shift (d : Fin 7) (axis : Bool) := (if axis then 6-d.val else 7-d.val)/2

def address {H q n m : ℕ} : V H q n m → Bool → ℕ × ℕ
  | .state (.test _ _ i _) _,_ => (i.val,0)
  | .state (.aggregate _ _ d i) _,_ => (i.val,d.val)
  | .state (.tree _ d i j) _,axis => (if axis then i.val else j.val,shift d axis)
  | .cell _ i j,axis | .marker _ i j,axis => (if axis then i.val else j.val,0)
  | .segment _ b i r,axis => if b=axis then (i.val,0) else (r.val,1)
  | _,_ => (0,0)

def readDigit {H : ℕ} (hH : 0<H) (i : Fin 3) (s : ℕ × ℕ) : Fin H :=
  ⟨(s.1 / H^(2-i.val-s.2))%H,Nat.mod_lt _ hH⟩

def digits {H q n m : ℕ} (hH : 0<H) (v : V H q n m) (z : Digit) : Fin H :=
  readDigit hH z.2 (address v z.1)

open ContractionStages

variable {H q n m k p : ℕ} (hH : 0<H)

end Lax552819.GridLate
end

-- Lax552819.GridGeometry
section
namespace Lax552819.GridGeometry

open GridLate GridPhysical GridStrips

def span : Shape → Bool → ℕ
  | .test b _,axis => if b=axis then 3 else 0
  | .aggregate b d,axis => if b=axis then 3-d.val else 0
  | .tree d,axis => 3-shift d axis
  | .cell,_ | .marker,_ => 3
  | .segment b,axis => if b=axis then 3 else 2
  | _,_ => 0

open GridCircuit

variable {H q n m k p : ℕ} (hH : 0<H)

end Lax552819.GridGeometry
end

-- Lax552819.GridSpatial
section
set_option synthInstance.maxSize 1024

namespace Lax552819.GridSpatial

open GridPhysical GridStrips GridCircuit GridLate GridGeometry

inductive Logic (H n m : ℕ)
  | test (x : Fin n) (b : Bool) (i : Fin (side H)) (e : Fin 8)
  | aggregate (x : Fin n) (b : Bool) (d : Fin 4) (i : Fin (side H))
  | clause (c : Fin m)
  | output
  deriving DecidableEq,Fintype

def gate {H n m : ℕ} : Logic H n m → Gate H n m
  | .test x b i e => .test x b i e
  | .aggregate x b d i => .aggregate x b d i
  | .clause c => .clause c
  | .output => .output

inductive Local (H q n : ℕ)
  | tree (x : Fin n) (d : Fin 7) (i j : Fin (side H)) (s : Fin q)
  | cell (x : Fin n) (i j : Fin (side H))
  | marker (x : Fin n) (i j : Fin (side H))
  | segment (x : Fin n) (b : Bool) (i : Fin (side H)) (r : Fin (groups H))
  deriving DecidableEq,Fintype

def field {H q n m : ℕ} : Local H q n → V H q n m
  | .tree x d i j s => .state (.tree x d i j) s
  | .cell x i j => .cell x i j
  | .marker x i j => .marker x i j
  | .segment x b i r => .segment x b i r

def split (H q n m : ℕ) : V H q n m ≃ (Logic H n m × Fin q) ⊕ Local H q n where
  toFun
    | .state (.test x b i e) s => .inl (.test x b i e,s)
    | .state (.aggregate x b d i) s => .inl (.aggregate x b d i,s)
    | .state (.clause c) s => .inl (.clause c,s)
    | .state .output s => .inl (.output,s)
    | .state (.tree x d i j) s => .inr (.tree x d i j s)
    | .cell x i j => .inr (.cell x i j)
    | .marker x i j => .inr (.marker x i j)
    | .segment x b i r => .inr (.segment x b i r)
  invFun
    | .inl (g,s) => .state (gate g) s
    | .inr o => field o
  left_inv v := by
    cases v with
    | state g s => cases g <;> rfl
    | cell | marker | segment => rfl
  right_inv := by rintro (⟨g,s⟩|v); cases g <;> rfl; cases v <;> rfl

inductive Role
  | tree (d : Fin 7)
  | cell | marker
  | segment (b : Bool)
  deriving DecidableEq,Fintype

def role {H q n : ℕ} : Local H q n → Fin n × Role
  | .tree x d .. => (x,.tree d)
  | .cell x .. => (x,.cell)
  | .marker x .. => (x,.marker)
  | .segment x b .. => (x,.segment b)

def shape : Role → Shape
  | .tree d => .tree d
  | .cell => .cell
  | .marker => .marker
  | .segment b => .segment b

def initial (a : Bool) : Role → Bool → ℕ
  | .cell,b => if a=b then 3 else 2
  | .segment b,axis => if b=axis then 3 else if b=a then 1 else 2
  | s,b => span (shape s) b

def baseMask (a : Bool) (s : Role) : Finset Digit := Finset.univ.filter (fun j => j.2.val < initial a s j.1)

/-- Stages 1 to 6 remove the lowest row digit; stages 7 to 12 do the
same for columns. Bigger coordinate sets are processed first. Stage 13
groups the unused segments by the same full tuple as the chosen ones. -/
def maskAt (r : ℕ) (a : Bool) (s : Role) : Finset Digit :=
  match s with
  | .segment b => if r<13 then baseMask a s else Finset.univ.filter fun j => j.2.val<(if b=j.1 then 3 else 1)
  | _ => (baseMask a s).filter fun j => j.2.val<2 ∨
    (baseMask a s).card + (if j.1 then min r 6 else min (r-6) 6) ≤ 6

def stamp {H q n : ℕ} (K : ℕ) : Local H q n → ℕ
  | .segment _ _ _ r => r.val%(K^8)
  | _ => 0

def code {H q n : ℕ} (hH : 0<H) (a : Fin n→Bool) (K t : ℕ) (v : Local H q n) :=
  (role v,(fun j => if j∈maskAt t (a (role v).1) (role v).2 then
    digits hH (field (m:=0) v) j else ⟨0,hH⟩),stamp K v)

def logicCode {H n m q k p : ℕ} (hk : 0<k) (C : Tables k p q) (skip : Fin m→Fin 3)
    (on : Gate H n m→Bool) (s : Logic H n m × Fin q) := GridGateStates.key hk C skip on (gate s.1,s.2)

def world {H n m q k p : ℕ} (hH : 0<H) (hk : 0<k) (C : Tables k p q) (a : Fin n → Bool)
    (skip : Fin m→Fin 3) (on : Gate H n m→Bool) (t : ℕ) (v : V H q n m) :=
  Sum.map (logicCode hk C skip on) (code (q:=q) hH a (4*k) t) (split H q n m v)

def budget (H n m K p : ℕ) := GridGateStates.gateBudget H n m K p + (H+n)*K^8 + 9*K + Fintype.card Role*(K^8*H)

open ContractionStages

variable {H n m q k p : ℕ} (hH : 0<H) (hk : 0<k) (C : Tables k p q) (F : Formula n m)
  (a : Fin n→Bool) (skip : Fin m→Fin 3)

axiom tiles (ok : ∀ c,F.sign c (skip c)=a (F.variableAt c (skip c))) :
    Relation.ReflTransGen (Step (native hH hk C F) (2*budget H n m (4*k) p+1))
      (parts (GridGateWorld.joint hk C a skip (GridGateStates.triggered a)))
      (parts (world hH hk C a skip (GridGateStates.triggered a) 13))

end Lax552819.GridSpatial
end
