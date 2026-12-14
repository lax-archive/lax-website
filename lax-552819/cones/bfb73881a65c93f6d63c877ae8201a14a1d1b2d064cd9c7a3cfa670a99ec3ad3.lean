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
import Mathlib.Data.ZMod.Basic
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
end Lax552819.Widths
end

-- Lax552819.PortEvents
section
namespace Lax552819.PortEvents

open Widths Lax185574.ConstructionWidth

abbrev Bits (m : ℕ) := Fin m → Bool

end Lax552819.PortEvents
end

-- Lax552819.PortCircuit
section
namespace Lax552819.PortCircuit
end Lax552819.PortCircuit
end

-- Lax552819.PortPhysical
section
namespace Lax552819.PortPhysical

open Widths PortEvents PortCircuit

def groups (m : ℕ) := (m+31)/32

def groupOf {m a : ℕ} (bound : a≤m) (i : Fin a) : Fin (groups m) := ⟨i.val/32, by
  have := i.isLt
  unfold groups
  omega⟩

structure Net (P X E : Type) (m l : ℕ) where
  arity : E → ℕ
  bound : ∀ e, arity e ≤ m
  input : E → Fin m → P
  target : (e : E) → Fin (arity e) → P
  inputInj : ∀ e, Function.Injective (input e)
  targetInj : ∀ e, Function.Injective (target e)
  disjoint : ∀ e i j, input e i ≠ target e j
  source : X → Fin l → Fin m → P
  guard : X → Fin l → P
  sourceInj : ∀ x b, Function.Injective (source x b)
  guardInj : ∀ x, Function.Injective (guard x)
  separate : ∀ x b i c, source x b i ≠ guard x c

inductive Vertex (P X E : Type) (m q l : ℕ)
  | state (port : P) (u : Fin q)
  | bank (e : E) (group : Fin (groups m)) (j : Fin q) (w : Bits m)
  | coordinate (x : X) (i : Fin m)
  | raw (x : X) (b : Fin l) (j : Fin (groups m*q)) (w : Bits m)
  | spare
  deriving DecidableEq, Fintype

variable {P X E : Type} {m q l N : ℕ} (d : Net P X E m l) (num : Vertex P X E m q l ≃ Fin N)

end Lax552819.PortPhysical
end

-- Lax552819.PortPaths
section
set_option synthInstance.maxSize 1024

namespace Lax552819.PortPaths

open Widths PortCircuit PortPhysical

inductive Sink (S X J : Type) (m l : ℕ)
  | full (s : S)
  | pin (j : J) (i : Fin m)
  | guard (x : X) (b : Fin l)
  deriving Fintype,DecidableEq

structure Plan (S X J E : Type) (m l : ℕ) where
  start : E→S
  stop : E→Sink S X J m l
  formulaOut : J→S
  rawOut : X→Fin l→S

inductive Name (S X J E : Type) (m l d : ℕ)
  | full (s : S) (i : Fin m)
  | pin (j : J) (i : Fin m)
  | guard (x : X) (b : Fin l)
  | relay (e : E) (t : Fin (d+1)) (i : Fin m)
  deriving Fintype,DecidableEq

inductive Link (E J : Type) (d : ℕ)
  | enter (e : E)
  | next (e : E) (t : Fin d)
  | leave (e : E)
  | formula (j : J)
  deriving Fintype,DecidableEq

variable {S X J E : Type} {m l q N : ℕ} (p : Plan S X J E m l) (hm : 0<m) (d : ℕ)

def slots : Sink S X J m l → ℕ
  | .full _ => m
  | _ => 1

def terminal : (w : Sink S X J m l) → Fin (slots w) → Name S X J E m l d
  | .full s,i => .full s i
  | .pin j b,_ => .pin j b
  | .guard x b,_ => .guard x b

include hm in
theorem slots_le (w : Sink S X J m l) : slots w ≤ m := by cases w <;> first | exact le_rfl | exact hm

theorem terminal_inj (w : Sink S X J m l) : Function.Injective (terminal (E:=E) d w) := by
  cases w <;> first | (intro i j eq;exact (Name.full.inj eq).2) | (change Function.Injective (fun _ : Fin 1 => _);exact fun _ _ _ => Subsingleton.elim _ _)

theorem terminal_ne (w : Sink S X J m l) (e : E) (u : Fin m) (j : Fin (slots w)) : Name.relay e (Fin.last d) u ≠ terminal d w j := by
  cases w <;> simp [terminal]

def net (hm : 0<m) (d : ℕ) : Net (Name S X J E m l d) X (Link E J d) m l where
  arity
    | .leave e => slots (p.stop e)
    | _ => m
  bound e := by cases e <;> first | exact le_rfl | exact slots_le hm _
  input
    | .enter e => .full (p.start e)
    | .next e t => .relay e t.castSucc
    | .leave e => .relay e (Fin.last d)
    | .formula j => .pin j
  target
    | .enter e => .relay e 0
    | .next e t => .relay e t.succ
    | .leave e => terminal d (p.stop e)
    | .formula j => .full (p.formulaOut j)
  inputInj e := by cases e <;> intro i j eq <;> simpa using eq
  targetInj e := by
    cases e with
    | leave e => exact terminal_inj d _
    | enter | next | formula =>
      intro i j eq
      simpa using eq
  disjoint e := by
    cases e with
    | enter | formula => intro _ _ h;cases h
    | next e t =>
      intro i j eq
      have bad := (Name.relay.inj eq).2.1
      have := congrArg Fin.val bad
      simp at this
    | leave e => exact terminal_ne d _ _
  source x b := .full (p.rawOut x b)
  guard x b := .guard x b
  sourceInj _ _ := by intro i j eq;simpa using eq
  guardInj _ := by intro i j eq;simpa using eq
  separate := by intro _ _ _ _ h;cases h

abbrev V := Vertex (Name S X J E m l d) X (Link E J d) m q l

variable (num : V (S:=S) (X:=X) (J:=J) (E:=E) (m:=m) (l:=l) (q:=q) d ≃ Fin N)

end Lax552819.PortPaths
end

-- Lax552819.PortProgram
section
namespace Lax552819.PortProgram
end Lax552819.PortProgram
end

-- Lax552819.GridReduction
section
namespace Lax552819.GridReduction
end Lax552819.GridReduction
end

-- Lax552819.ContractionStages
section
namespace Lax552819.ContractionStages
end Lax552819.ContractionStages
end

-- Lax552819.TupleCycles
section
namespace Lax552819.TupleCycles

abbrev Tuple (K : ℕ) := Fin 8 → Fin K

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

/-- The adjacency table only reads these functions. Code separation and
injectivity enter in the proofs about the resulting graph. -/
structure Tables (k p q : ℕ) where
  full : Fin q → Fin (4*k) → Bool
  partialCode : Fin p → Fin (4*k) → Bool
  triple : Fin q → Fin 3 → Fin p
  order : Fin ((4*k)^8) ≃ Tuple (4*k)

end Lax552819.GridPhysical
end

-- Lax552819.GridStrips
section
namespace Lax552819.GridStrips

open GridPhysical GridCircuit ContractionStages

def bag {U X : Type} [Fintype U] [DecidableEq X] (c : U → X) (v : U) := Finset.univ.filter (fun w => c w=c v)

def parts {U X : Type} [Fintype U] [DecidableEq U] [DecidableEq X] (c : U → X) := Finset.univ.image (bag c)

variable {H q n m k p : ℕ} (pH : 0<H) (hk : 0<k) (C : Tables k p q) (F : Formula n m)

end Lax552819.GridStrips
end

-- Lax552819.BankNetwork
section
namespace Lax552819.BankNetwork

open PortEvents ContractionStages Lax228581.TwinWidth

open GridStrips (parts bag)

inductive Role (m : ℕ)
  | absent | uniform | source (i : Fin m) | target
  deriving DecidableEq,Fintype

variable {P F : Type} [Fintype P] [Fintype F] [DecidableEq P] [DecidableEq F] {m q : ℕ}

structure System (P F : Type) (m : ℕ) where
  size : P→ℕ
  role : F→P→Role m

structure Cut (P F : Type) (m : ℕ) where
  take : P→ℕ
  group : F→ℕ
  mask : F→Bits m→Bool

variable (W : System P F m)

def dynamic : Role m → Bool
  | .source _ | .target => true
  | _ => false

def incident (S : Cut P F m) (p : P) : Finset F :=
  Finset.univ.filter fun f=>0<S.group f ∧ dynamic (W.role f p)=true

end Lax552819.BankNetwork
end

-- Lax552819.BankModel
section
namespace Lax552819.BankModel

open BankNetwork PortEvents PortPhysical ContractionStages

open GridStrips (bag parts)

inductive Place (P X : Type) (m : ℕ)
  | signal (p : P)
  | coordinate (x : X) (i : Fin m)
  | spare
  deriving Fintype,DecidableEq

inductive Family (E X : Type) (l m : ℕ)
  | ordinary (e : E) (g : Fin (groups m))
  | raw (x : X) (b : Fin l) (g : Fin (groups m))
  deriving Fintype,DecidableEq

variable {P E X : Type} {m l q N : ℕ}

def size (q : ℕ) : Place P X m→ℕ
  | .signal _ => q
  | _=>1

noncomputable def role (d : Net P X E m l) : Family E X l m → Place P X m → Role m := by
  classical
  exact fun f p => match f,p with
  | .ordinary e g,.signal u =>
    if ∃t, u=d.target e t ∧ groupOf (d.bound e) t=g then .target
    else if h : (∃t,groupOf (d.bound e) t=g) ∧ ∃i,u=d.input e i then .source h.2.choose else .absent
  | .raw x b g,.signal u =>
    if u=d.guard x b then .uniform
    else if ∃i,u=d.source x b i ∧ groupOf le_rfl i=g then .target else .absent
  | .raw x _ _,.coordinate y i => if x=y then .source i else .absent
  | _,_ => .absent

noncomputable def system (d : Net P X E m l) (q : ℕ) : System (Place P X m) (Family E X l m) m :=
  ⟨size q,role d⟩

variable (d : Net P X E m l)

variable [Fintype P] [Fintype E] [Fintype X] [DecidableEq P] [DecidableEq E] [DecidableEq X]

end Lax552819.BankModel
end

-- Lax552819.PortIncidence
section
set_option synthInstance.maxSize 2048

namespace Lax552819.PortIncidence

open PortPaths PortPhysical PortProgram PortEvents BankModel BankNetwork ContractionStages

open GridStrips (parts)

variable {S X J E : Type} [Fintype E] [Fintype J] [DecidableEq E] [DecidableEq J] [DecidableEq S] [DecidableEq X]

variable {m l d q N : ℕ} (p : Plan S X J E m l)

structure Bounded (p : Plan S X J E m l) : Prop where
  starts : ∀s,(Finset.univ.filter (fun e=>p.start e=s)).card≤2
  stops : ∀s,(Finset.univ.filter (fun e=>p.stop e=s)).card≤2
  formulas : Function.Injective p.formulaOut
  raws : ∀x b y v,p.rawOut x b=p.rawOut y v → x=y ∧ b=v

variable [Fintype X] [Fintype S]

abbrev Base (S X J E : Type) (m l d : ℕ) := Name S X J E m l d

abbrev Position (S X J E : Type) (m l d : ℕ) := Place (Base S X J E m l d) X m

abbrev NetworkCut (S X J E : Type) (m l d : ℕ) :=
  Cut (Position S X J E m l d) (Family (Link E J d) X l m) m

def Selected (cut : NetworkCut S X J E m l d) (pick : X→Fin l) :=
  ∀ x b g,0<cut.group (.raw x b g) → b=pick x

axiom incidence (bounded : Bounded p) (hm : 0<m) (q : ℕ) (cut : NetworkCut S X J E m l d)
    (pick : X→Fin l) (one : Selected cut pick) (place : Position S X J E m l d) :
    (incident (system (net p hm d) q) cut place).card≤6*groups m

section Ranking

variable {P F : Type} [Fintype P] [Fintype F] [DecidableEq P] [DecidableEq F]

open Lax228581.TwinWidth

variable {q N : ℕ}

end Ranking

end Lax552819.PortIncidence
end
