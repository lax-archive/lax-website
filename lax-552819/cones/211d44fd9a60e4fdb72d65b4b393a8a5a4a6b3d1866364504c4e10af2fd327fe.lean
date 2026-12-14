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

noncomputable def matrix (n : ℕ) (R : Fin n → Fin n → Prop) : Word := by
  classical
  exact (List.ofFn fun i => List.ofFn fun j => decide (R i j)).flatten

noncomputable def Graph.bits (G : Graph) : Word :=
  encodeNat G.n ++ matrix G.n G.edges.Adj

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

end Lax552819.Algorithms
end

-- Lax552819.GridReduction
section
namespace Lax552819.GridReduction

open Widths Algorithms Lax429075.Satisfiability Lax434930.PolynomialTime

def size (x : Word) := max 2 (x.length+1)

def scale (A t₀ : ℕ) (x : Word) := max t₀ (A * Nat.clog 2 (size x))

def codeLength (t : ℕ) := 96*t

def threshold (t : ℕ) := 64^t / (8*codeLength t)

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

/-- Any numbering of this finite vertex set gives the identical graph
up to relabeling. -/
def graph {H n m k p q N : ℕ} (pos : 0 < H) (hk : 0 < k) (hq : 0 < q) (C : Tables k p q)
    (F : Formula n m) (e : Vertex H q n m ≃ Fin N) : Graph where
  n := N
  nonempty := (e (.state .output ⟨0,hq⟩)).isLt.bot_lt
  edges := (SimpleGraph.fromRel (relation pos hk C F)).comap e.symm

end Lax552819.GridPhysical
end

-- Lax552819.GridCodes
section
namespace Lax552819.GridCodes

abbrev Cube (n : ℕ) := Fin n → Bool

def bits (n a : ℕ) : Cube n := fun i => a.testBit i.val

def accept (n r : ℕ) (mask : List Bool) : Bool :=
  decide (∀ i : Fin mask.length, mask[i] = true → r < hammingDist (bits n i.val) (bits n mask.length))

def scan (n r : ℕ) : ℕ → List Bool
  | 0 => []
  | k+1 => let mask := scan n r k; mask ++ [accept n r mask]

def indices (n r : ℕ) :=
  ((List.range (2^n)).filter fun i => ((scan n r (2^n))[i]?).getD false)

/-- The first $64^t$ accepted rows, in numeric order. -/
def words (t : ℕ) : List (Cube (96*t)) :=
  ((indices (96*t) (24*t)).take (64^t)).map (bits (96*t))

end Lax552819.GridCodes
end

-- Lax552819.GridInstance
section
namespace Lax552819.GridInstance

open Widths GridPhysical GridCodes GridCircuit GridReduction TupleCycles

/-- Mixed-radix numbering of the state, cell, private marker and segment constructors. -/
structure Numbered (α : Type) where
  size : ℕ
  equiv : α ≃ Fin size

def digit (n : ℕ) : Numbered (Fin n) := ⟨n,Equiv.refl _⟩

def flag : Numbered Bool := ⟨2,finTwoEquiv.symm⟩

def sole : Numbered Unit := ⟨1,finOneEquiv.symm⟩

def add {α β : Type} (a : Numbered α) (b : Numbered β) : Numbered (α ⊕ β) :=
  ⟨a.size+b.size,(Equiv.sumCongr a.equiv b.equiv).trans finSumFinEquiv⟩

def pair {α β : Type} (a : Numbered α) (b : Numbered β) : Numbered ((_ : α) × β) :=
  ⟨a.size*b.size,(Equiv.sigmaEquivProd _ _).trans ((Equiv.prodCongr a.equiv b.equiv).trans finProdFinEquiv)⟩

def transport {α β : Type} (e : α ≃ β) (a : Numbered β) : Numbered α := ⟨a.size,e.trans a.equiv⟩

def gates (H n m : ℕ) : Numbered (Gate H n m) :=
  let line := digit (side H)
  let test := pair (digit n) (pair flag (pair line (digit 8)))
  let agg := pair (digit n) (pair flag (pair (digit 4) line))
  let tree := pair (digit n) (pair (digit 7) (pair line line))
  transport (Gate.proxyTypeEquiv H n m).symm (add test (add agg (add (digit m) (add sole tree))))

def vertices (H q n m : ℕ) : Numbered (Vertex H q n m) :=
  let line := digit (side H)
  let cell := pair (digit n) (pair line line)
  let seg := pair (digit n) (pair flag (pair line (digit (groups H))))
  transport (Vertex.proxyTypeEquiv H q n m).symm (add (pair (gates H n m) (digit q)) (add cell (add cell seg)))

def height (t : ℕ) := 32^t

def codeIx {t : ℕ} (a : Fin (64^t)) : Cube (96*t) :=
  ((words t)[a.val]?).getD (fun _ => false)

def table {t : ℕ} (a : Fin (64^t)) (i : Fin (4*(24*t))) :=
  codeIx a ⟨i.val,by have := i.isLt; omega⟩

def smallIx {t : ℕ} (a : Fin (4^t)) : Fin (64^t) := Fin.castLE (Nat.pow_le_pow_left (by decide) _) a

def tripleIx (t : ℕ) : Fin (64^t) ≃ (Fin 3 → Fin (4^t)) :=
  (finCongr (by rw [←pow_mul,show 64 = 4^3 by decide,←pow_mul]; congr 1; omega)).trans finFunctionFinEquiv.symm

end Lax552819.GridInstance
end

-- Lax552819.GridNormal
section
namespace Lax552819.GridNormal

open GridCircuit Lax434930.PolynomialTime

inductive Phase | outer | clause | unary (n : ℕ) | sign (n : ℕ) | done | bad
  deriving DecidableEq

def next : Phase → Bool → Phase
  | .outer,true => .clause
  | .outer,false => .done
  | .clause,true => .unary 0
  | .clause,false => .outer
  | .unary n,true => .unary (n+1)
  | .unary n,false => .sign n
  | .sign _,_ => .clause
  | _,_ => .bad

def variableIndex : Phase → ℕ
  | .sign n => n
  | _ => 0

def permit : Phase → Bool → Bool → Bool
  | .clause,false,u => u
  | _,_,_ => true

def storeBit : Phase → Bool → Bool → Bool → Bool
  | .outer,_,_,_ => false
  | .sign _,b,u,x => u || (x == b)
  | _,_,u,_ => u

def bit (x : Word) (i : ℕ) := (x[i]?).getD false

def phaseAt (x : Word) : ℕ → Phase
  | 0 => .outer
  | i+1 => next (phaseAt x i) (bit x i)

def check (x : Word) (i : ℕ) (u v a : Bool) : Bool :=
  let s := phaseAt x i
  let b := bit x i
  if i < x.length then permit s b u && (v == storeBit s b u a)
  else decide (s = .done)

def nvars (x : Word) := (x.length+1)+(x.length+2)+3

def nclauses (x : Word) := (x.length+1)*8

/-- The three local variables are the accumulator before and after the
input bit and the original unary-indexed variable read at a sign bit. -/
def locals (x : Word) (i : Fin (x.length+1)) : Fin 3 → Fin (nvars x) :=
  ![⟨x.length+1+i.val,by unfold nvars; omega⟩,
    ⟨x.length+1+(i.val+1),by unfold nvars; omega⟩,
    ⟨min (variableIndex (phaseAt x i.val)) x.length,by unfold nvars; omega⟩]

def dummy (x : Word) (j : Fin 3) : Fin (nvars x) :=
  ⟨(x.length+1)+(x.length+2)+j.val,by unfold nvars; omega⟩

def triple : Fin 8 ≃ (Fin 3 → Bool) :=
  (finFunctionFinEquiv (n := 3) (m := 2)).symm.trans (Equiv.piCongrRight (fun _ => finTwoEquiv))

def normalized (x : Word) : Formula (nvars x) (nclauses x) where
  variableAt c :=
    let p := (finProdFinEquiv.symm c : Fin (x.length+1) × Fin 8)
    let b := triple p.2
    if check x p.1 (b 0) (b 1) (b 2) then dummy x else locals x p.1
  sign c j :=
    let p := (finProdFinEquiv.symm c : Fin (x.length+1) × Fin 8)
    let b := triple p.2
    if check x p.1 (b 0) (b 1) (b 2) then true else !(b j)

end Lax552819.GridNormal
end

-- Lax552819.SATGrid
section
set_option synthInstance.maxSize 1024

namespace Lax552819.SATGrid

open GridPhysical GridInstance GridReduction GridNormal Widths Lax434930.PolynomialTime

def codesAt (t : ℕ) : Tables (24*t) (4^t) (64^t) :=
  ⟨table,fun a => table (smallIx a),tripleIx t,finFunctionFinEquiv.symm⟩

def output (A t₀ : ℕ) (h₀ : 0<t₀) (x : Word) : Graph :=
  let t := scale A t₀ x
  let C := codesAt t
  graph (H := height t) (by unfold height; positivity) (by have : 0 < scale A t₀ x := h₀.trans_le (Nat.le_max_left ..); dsimp [t]; omega)
    (by positivity : 0<64^t) C (normalized x) (vertices (height t) (64^t) (nvars x) (nclauses x)).equiv

axiom write_graph (A t₀ : ℕ) (h₀ : 0<t₀) : Algorithms.Poly id Algorithms.Request.bits (fun x =>
    ⟨output A t₀ h₀ x,some (threshold (scale A t₀ x))⟩)

end Lax552819.SATGrid
end
