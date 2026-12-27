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
import Mathlib.Data.List.Lex
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Nat.Notation
import Mathlib.Data.Rat.Defs
import Mathlib.Data.Set.Card
import Mathlib.ModelTheory.Basic
import Mathlib.Order.Lattice.Nat
import Mathlib.Tactic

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

-- Lax552819.Widths
section
namespace Lax552819.Widths
end Lax552819.Widths
end

-- Lax552819.ContractionStages
section
namespace Lax552819.ContractionStages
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

-- Lax552819.RoutingLayers
section
namespace Lax552819.RoutingLayers

open MatchingRounds SparseRounds

abbrev Bits := ℕ → Bool

abbrev Layer := Option (Bool × ℕ)

abbrev Name := Layer × Bits × Bits

def level (b : Bool) : ℕ → Layer
  | 0 => none
  | i+1 => some (b,i)

def take (t : ℕ) (x : Bits) : Bits := fun i => if i < t then x i else false

def addr (t : ℕ) (b : Bool) (i : ℕ) (x y : Bits) : Name :=
  (level b i, take t x, take (min i t) y)

inductive Link (t N : ℕ) : Name → Name → Prop
  | down (b i x y) (h : i < N) : Link t N (addr t b i x y) (addr t b (i+1) x y)
  | across (x y) : Link t N (addr t false N x y) (addr t true N y x)

end Lax552819.RoutingLayers
end

-- Lax552819.Attachments
section
namespace Lax552819.Attachments

open MatchingRounds SparseRounds RoutingLayers

abbrev Site := Name × ℕ × ℕ

def TreeLink (a b : Name × ℕ) : Prop :=
  a.1 = b.1 ∧ (a.2 / 2 = b.2 ∨ b.2 / 2 = a.2)

def Compatible (x y : Site) : Prop :=
  (x.1 = y.1 ∧ x.2.1 = y.2.1 ∧
    (x.2.2 = 0 ∨ y.2.2 = 0 ∨ (x.2.2 ≤ y.2.2 + 1 ∧ y.2.2 ≤ x.2.2 + 1))) ∨
  (x.2.2 = 0 ∧ y.2.2 = 0 ∧ (TreeLink (x.1,x.2.1) (y.1,y.2.1) ∨
    (x.2.1 = 0 ∧ y.2.1 = 0)))

end Lax552819.Attachments
end

-- Lax552819.Algorithms
section
namespace Lax552819.Algorithms
end Lax552819.Algorithms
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

end Table

end Lax552819.MatchingTables
end

-- Lax552819.ErasureClock
section
namespace Lax552819.ErasureClock

open MatchingTables MatchingRounds Attachments RoutingLayers

variable (T : Table)

def siteArm (s : ℕ → Site) (m : Fin T.m) (i : Bool) : Arm Site :=
  (s (T.endpt m i).1,(T.endpt m i).2)

structure Frame where
  s : ℕ → Site
  line : Fin T.m → ℕ
  separated : ∀ m n i j, siteArm T s m i = siteArm T s n j → line m = line n ∧ i = j
  fixed : ∀ m n, line m = line n → ∀ i, siteArm T s m i = siteArm T s n i
  t : ℕ
  N : ℕ
  pos : 0 < N
  len : t ≤ N
  valid : ∀ x, ∃ b i u v, i ≤ N ∧ (s x).1 = addr t b i u v
  anchor : ∀ x, (s x).2.1 = 0 → (s x).2.2 = 0
  edges : ∀ m i j, let x := s (T.endpt m i).1
                   let y := s (T.endpt m j).1
                   Compatible x y ∧ (x.1 = y.1 ∨ Link t N x.1 y.1 ∨ Link t N y.1 x.1)

def Agree (k : ℕ) (u v : Bits) : Prop :=
  ∀ j, k ≤ j → u j = v j

def Predicts {M : Type} (line : M → ℕ) (read : M → Bool → Bits) : Prop :=
  ∀ (l k : ℕ) (i : Bool), ∃ j, ∀ m n, line m = l → line n = l →
    Agree k (read m (!i)) (read n (!i)) →
    ∀ r, k ≤ r → r ≠ j → read m i r = read n i r

structure Clock (B : Frame T) where
  bits : ℕ → Bits
  stop : ℕ
  distinct : ∀ x y, B.s x = B.s y → Agree 0 (bits x) (bits y) → x = y
  done : ∀ x y, B.s x = B.s y → Agree stop (bits x) (bits y)
  predicts : Predicts B.line (fun m i => bits (T.endpt m i).1)

end Lax552819.ErasureClock
end

-- Lax552819.SlotPath
section
namespace Lax552819.SlotPath

open scoped Classical

variable {A B : Type}

noncomputable def time (p m q : ℕ) (s : A) (slots : A → ℕ) (x : A × Fin m) :=
  if x.1 = s then q+x.2.val else 2*p*x.2.val + slots x.1

end Lax552819.SlotPath
end

-- Lax552819.ComparisonClock
section
namespace Lax552819.ComparisonClock

open ErasureClock SlotPath RoutingLayers MatchingTables

open scoped Classical

structure Comparison (p : ℕ) where
  A : Type
  B : Type
  fin : Fintype B
  a : A
  b : B
  f : A → Fin p
  g : B → Fin p
  hf : Function.Injective f
  hg : Function.Injective g
  π : B → A
  onto : Function.Surjective π
  selected : π b = a

variable {p m q : ℕ}

abbrev Columns (A : Type) (m : ℕ) := A × Fin m → Bool

def phase (p m q j : ℕ) := j < 2*p*m ∨ (q ≤ j ∧ j < q+m)

noncomputable def write {A : Type} (p m q : ℕ) (s : A) (u : A → ℕ)
    (x : Columns A m) (z : Bits) : Bits :=
  fun j => if phase p m q j then
    decide (∃ c, time p m q s u c = j ∧ x c = true) else z j

inductive Entry (p m : ℕ) where
  | fixed (v : Bits)
  | path (D : Comparison p) (i : ℕ) (x : Columns D.A m) (z : Bits)

def region : Entry p m → Option (Comparison p × ℕ)
  | .fixed _ => none
  | .path d i _ _ => some (d,i)

noncomputable def initial (q : ℕ) : Entry p m → Bits
  | .fixed v => v
  | .path d _ x z => write p m q d.a (fun a => (d.f a).val) x z

noncomputable def along (q : ℕ) (d : Comparison p) (i : ℕ) (x : Columns d.A m) (z : Bits) :
    Entry p m :=
  if i = 0 then .fixed (write p m q d.a (fun a => (d.f a).val) x z) else .path d i x z

noncomputable def copied (q : ℕ) (d : Comparison p) (x : Columns d.A m) (z : Bits) :
    Entry p m :=
  .fixed (write p m q d.b (fun b => (d.g b).val) (fun c => x (d.π c.1,c.2)) z)

def Test {M : Type} (line : M → ℕ) (l : ℕ) (read : M → Bool → Bits) : Prop :=
  ∀ k (i : Bool), ∃ j, ∀ u v, line u = l → line v = l →
    Agree k (read u (!i)) (read v (!i)) →
    ∀ r, k ≤ r → r ≠ j → read u i r = read v i r

def Wired {M : Type} (line : M → ℕ) (l q : ℕ) (e : M → Bool → Entry p m) : Prop :=
  ((∀ u, line u = l → ∀ i, region (e u i) = none) ∧
    Test line l (fun u i => initial q (e u i))) ∨
  (∃ (d : Comparison p) (i : ℕ), ∀ u, line u = l → ∃ x z,
    e u false = along q d i x z ∧ e u true = along q d (i+1) x z) ∨
  (∃ d : Comparison p, ∀ u, line u = l → ∃ x z,
    e u false = along q d (2*p) x z ∧ e u true = copied q d x z)

structure Program (T : Table) (B : Frame T) (p m q : ℕ) where
  late : 2*p*m ≤ q
  stop : ℕ
  finish : q+m ≤ stop
  e : ℕ → Entry p m
  same : ∀ x y, B.s x = B.s y → region (e x) = region (e y)
  distinct : ∀ x y, B.s x = B.s y → Agree 0 (initial q (e x)) (initial q (e y)) → x = y
  done : ∀ x y, B.s x = B.s y → Agree stop (initial q (e x)) (initial q (e y))
  links : ∀ l, Wired B.line l q (fun u i => e (T.endpt u i).1)

axiom assemble {T : Table} {B : Frame T} {p m q : ℕ} (P : Program T B p m q) :
    Nonempty (Clock T B)

end Lax552819.ComparisonClock
end
