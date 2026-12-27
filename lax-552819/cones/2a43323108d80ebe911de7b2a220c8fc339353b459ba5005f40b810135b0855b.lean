-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Lean.Elab.Deriving.Basic
import Lean.Elab.Deriving.Util
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Analysis.SpecialFunctions.BinaryEntropy
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Walk.Basic
import Mathlib.Computability.Partrec
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.ENat.Basic
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Sort
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.List.Lex
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Nat.Notation
import Mathlib.Data.Rat.Defs
import Mathlib.Data.Set.Card
import Mathlib.ModelTheory.Basic
import Mathlib.Order.Lattice.Nat
import Mathlib.Tactic
import Mathlib.Topology.UnitInterval

-- Lax434930.PolynomialTime
section
namespace Lax434930.PolynomialTime

/-- A finite binary string. -/
abbrev Word := List Bool

end Lax434930.PolynomialTime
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

end Lax552819.Algorithms
end

-- Lax552819.Directory
section
namespace Lax552819.Directory

variable {N : ℕ}

def atRank (s : Finset (Fin N)) := s.orderIsoOfFin rfl

end Lax552819.Directory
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

-- Lax552819.ArmCatalogue
section
namespace Lax552819.ArmCatalogue

open MatchingTables MatchingRounds Algorithms Directory Lax429075.Encoding

open Lax434930.PolynomialTime

structure Book where
  n : ℕ
  N : ℕ
  pos : 0 < n
  used : Finset (Fin N)
  side : Fin N → Bool → Arm (Fin n)
  unique : ∀ i ∈ used, ∀ j ∈ used, ∀ a b, side i a = side j b → i = j ∧ a = b

namespace Book

variable (D : Book)

def armNo (x : Arm (Fin D.n)) : Fin (3*D.n) := ⟨3*x.1.val+x.2.val,by omega⟩

def rankAt (k : Fin (2*D.used.card)) : Fin D.used.card := ⟨k.val/2,by omega⟩

def parity (k : ℕ) : Bool := decide (k%2 = 1)

def cell (k : Fin (2*D.used.card)) :=
  D.armNo (D.side (atRank D.used (D.rankAt k)).val (parity k.val))

def table : Table where
  n := D.n
  m := D.used.card
  pos := D.pos
  cell := D.cell
  unique := by
    intro i j eq
    have ha : Function.Injective D.armNo := by
      rintro ⟨x,a⟩ ⟨y,b⟩ h
      simp only [armNo,Fin.mk.injEq,Prod.mk.injEq] at h ⊢
      omega
    obtain ⟨h,e⟩ := D.unique _ (atRank D.used (D.rankAt i)).property _
      (atRank D.used (D.rankAt j)).property _ _ (ha eq)
    have q := (atRank D.used).injective (Subtype.ext h)
    simp only [rankAt,Fin.mk.injEq] at q
    simp only [parity,decide_eq_decide] at e
    omega

def fields : List ℕ := D.n :: D.N ::
  (List.ofFn (fun i : Fin D.N => if i ∈ D.used then 1 else 0) ++
   List.ofFn (fun i : Fin (2*D.N) =>
     (D.armNo (D.side ⟨i.val/2,by omega⟩ (parity i.val))).val))

def bits : Word := D.fields.flatMap encodeNat

end Book

end Lax552819.ArmCatalogue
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

end Lax552819.ComparisonClock
end

-- Lax552819.EntropyCut
section
namespace Lax552819.EntropyCut
end Lax552819.EntropyCut
end

-- Lax552819.RootEntropy
section
namespace Lax552819.RootEntropy
end Lax552819.RootEntropy
end

-- Lax552819.NoiseThresholds
section
namespace Lax552819.NoiseThresholds

structure Tuning (A b p : ℕ) where
  θ : ℕ → ℝ
  β : ℕ → ℝ
  u : ℕ → ℝ
  τ : ℝ
  ρ : ℝ
  initial : β 0 = 1/8
  noise : ∀ j, 0 < θ j ∧ θ j ≤ 1/8
  monotone : Antitone θ
  pattern : ∀ j, u j = θ j ^ p
  positive : ∀ j, 0 < β j
  mass : ∀ j, 0 < u j
  decreasing : ∀ j, β (j+1) ≤ β j
  scale : ∀ j, p * β (j+1) = u j * (β j / 2)
  precision : 0 < τ ∧ τ ≤ 1/128 ∧ ∀ j ≤ 2*b, 4*τ ≤ β j
  bias : 0 < ρ ∧ ρ ≤ 1/2 ∧ ∀ j ≤ 2*b, ρ ≤ u j
  budget : ∀ j ≤ 2*b, τ * Real.log 2 + 2*A*p * Real.binEntropy (2*θ j) ≤ β j / 2 * Real.log 2

end Lax552819.NoiseThresholds
end

-- Lax552819.ColumnMasks
section
namespace Lax552819.ColumnMasks

open scoped Classical

variable {p : ℕ}

abbrev Vector (p : ℕ) := Fin p → Bool

abbrev Index (p : ℕ) := Fin p → Fin p

def zero (p : ℕ) : Vector p := fun _ => false

def toggle (f : Index p) (x y : Vector p) : Vector p := fun i => x (f i) ^^ y i

structure Law (p : ℕ) where
  mass : Vector p → ℝ
  pos : ∀ x, 0 < mass x
  total : ∑ x, mass x = 1

def Full (P : Law p) (u : ℝ) : Prop := ∀ x, u ≤ P.mass x

def Light (P : Law p) (θ : ℝ) : Prop := 1 - θ ≤ P.mass (zero p)

def Sends (f : Index p) (P R Q : Law p) : Prop :=
  ∀ z, Q.mass z = ∑ x, P.mass x * R.mass (toggle f x z)

end Lax552819.ColumnMasks
end

-- Lax552819.LocalColorings
section
namespace Lax552819.LocalColorings

variable {V : Type} {r : ℕ}

def Proper (F : SimpleGraph V) (S : Set V) (a : V → Fin r) : Prop :=
  ∀ u ∈ S, ∀ v ∈ S, F.Adj u v → a u ≠ a v

def Colorable (F : SimpleGraph V) (r : ℕ) : Prop :=
  ∃ a : V → Fin r, ∀ u v, F.Adj u v → a u ≠ a v

end Lax552819.LocalColorings
end

-- Lax552819.ObservationEntropy
section
namespace Lax552819.ObservationEntropy

open scoped Classical

variable {I Ω : Type} [Fintype Ω]

structure Experiment (I Ω : Type) [Fintype Ω] where
  prob : Ω → ℝ
  pos : ∀ x, 0 < prob x
  total : ∑ x, prob x = 1
  read : I → Ω → ℕ

def Agree (E : Experiment I Ω) (A : Finset I) (x y : Ω) : Prop :=
  ∀ i ∈ A, E.read i x = E.read i y

noncomputable def mass (E : Experiment I Ω) (A : Finset I) (x : Ω) : ℝ :=
  ∑ y ∈ Finset.univ.filter (Agree E A x), E.prob y

noncomputable def entropy (E : Experiment I Ω) (A : Finset I) : ℝ :=
  -(∑ x, E.prob x * Real.log (mass E A x))

end Lax552819.ObservationEntropy
end

-- Lax552819.Reweight
section
namespace Lax552819.Reweight

open ObservationEntropy

variable {I Ω : Type} [DecidableEq I] [Fintype Ω]

structure Change (P Q : Experiment I Ω) (B : Finset I) (c : ℝ) : Prop where
  same : P.read = Q.read
  domination : ∀ x, c * P.prob x ≤ Q.prob x
  constant : ∀ x y, Agree P B x y → Q.prob x / P.prob x = Q.prob y / P.prob y

end Lax552819.Reweight
end

-- Lax552819.ColumnInformation
section
namespace Lax552819.ColumnInformation

open ObservationEntropy Reweight

variable {I Ω L : Type} [DecidableEq I] [Fintype Ω] [DecidableEq L]

/-- Adding $i$ supplies the same entropy under both conditionings. -/
def Stable (P : Experiment I Ω) (i : I) (A B : Finset I) : Prop :=
  entropy P (insert i A) - entropy P A = entropy P (insert i B) - entropy P B

/-- $A$ is the background and past columns. The new column consists of
the observations $x(a)$ for the labels $a$ in $S$. The set $R(a)$
contains every other string. The two stable increments express
independence within the comparison column and across original columns. -/
def Column (P : Experiment I Ω) (S : Finset L) (R : L → Finset I) (u : ℝ)
    (A B : Finset I) : Prop :=
  ∃ (x : L → I) (Q : Experiment I Ω) (c e : ℝ),
    B = A ∪ S.image x ∧ 0 ≤ c ∧ 0 ≤ e ∧ c*e = u ∧
    Change P Q B c ∧ Change Q P B e ∧
    ∀ a ∈ S, (S.erase a).image x ⊆ R a ∧
      (∀ U ⊆ S.erase a, Stable Q (x a) (A ∪ U.image x) (A ∪ (S.erase a).image x)) ∧
      Stable P (x a) (A ∪ (S.erase a).image x) (A ∪ R a)

end Lax552819.ColumnInformation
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

end Lax552819.PointWalks
end

-- Lax552819.WalkEntropy
section
namespace Lax552819.WalkEntropy

open ObservationEntropy EntropyCut ContractionStages Widths

variable {I Ω : Type} [DecidableEq I] [Fintype Ω]

def Trip (E : Experiment I Ω) (U : Finset I) (k : I) (cost : ℝ) : Prop :=
  ∃ (T : MatchingTables.Table) (f : Fin T.n → ℕ) (d : ℕ) (len : Ω → ℕ)
      (start finish : Ω → Fin T.n),
    PointWalks.Small T d f ∧
    (∑ x, E.prob x * (4 * len x * Real.log (d+4))) ≤ cost ∧
    (∀ x y, Agree E U x y → len x = len y) ∧
    (∀ x y, Agree E U x y → f (start x) = f (start y)) ∧
    (∀ x y, f (finish x) = f (finish y) → E.read k x = E.read k y) ∧
    ∀ x, PointWalks.Trip T (start x) (finish x) (len x)

end Lax552819.WalkEntropy
end

-- Lax552819.MaskEntropy
section
namespace Lax552819.MaskEntropy

open ObservationEntropy WalkEntropy

variable {I Ω : Type} [DecidableEq I] [Fintype Ω]

def Masked (P : Experiment I Ω) (U : Finset I) (k : I) (limit : ℝ) : Prop :=
  ∃ (n : ℕ) (w : Ω → ℕ) (t overhead rate : ℝ),
    0 < t ∧ t ≤ 1/2 ∧ 0 ≤ rate ∧ (∀ x, w x ≤ n) ∧
    (∑ x, P.prob x * w x) ≤ n * t ∧
    overhead + rate * (n * Real.binEntropy t) ≤ limit ∧
    Trip P U k (∑ x, P.prob x * (overhead + rate * Real.log (n.choose (w x))))

end Lax552819.MaskEntropy
end

-- Lax552819.ScoreComparison
section
namespace Lax552819.ScoreComparison

open ObservationEntropy Reweight ColumnInformation WalkEntropy

variable {L : Type} [DecidableEq L]

/-- $A$ contains everything at the new site outside the extensions.
Adding the extension columns gives $B$ and determines the new part.
$C$ includes the old background, the mask and the new local data.
It can also include $A$, since this information is redundant given $C$. -/
def Comparison (S : Finset L) (f : ℝ) (g : L → ℝ) (β u : ℝ) : Prop :=
  ∃ (I Ω : Type) (_ : DecidableEq I) (_ : Fintype Ω) (P : Experiment I Ω)
    (old new : I) (A B C : Finset I) (R : L → Finset I) (scale : ℝ),
    0 < scale ∧ A ⊆ C ∧
    entropy P (insert old C) - entropy P C = scale * f ∧
    entropy P (insert new B) = entropy P B ∧
    (∀ a ∈ S, entropy P (insert new (A ∪ R a)) - entropy P (A ∪ R a) = scale * g a) ∧
    MaskEntropy.Masked P (insert new C) old (scale * (β/2)) ∧
    Relation.ReflTransGen (Column P S R u) A B

end Lax552819.ScoreComparison
end

-- Lax552819.WindowBound
section
namespace Lax552819.WindowBound

open ObservationEntropy

open scoped Classical

variable {L I Ω : Type} [DecidableEq L] [DecidableEq I] [Fintype Ω] {d : ℕ}

abbrev Index (L : Type) (d : ℕ) := L × Fin (32*d)

def row (d : ℕ) (a : L) : Finset (Index L d) :=
  Finset.univ.image fun i => (a,i)

noncomputable def given (H : Finset I → ℝ) (j : I) (U : Finset I) : ℝ :=
  H (insert j U) - H U

/-- $Z$ denotes all data outside the chosen windows and the control.
$V,W$ extend $Z$ by the old and translated windows, respectively.
$j,k$ are observations of the initial and final part. -/
def Translation (E : Experiment I Ω) (j : I) (U : Finset I) (limit : ℝ) : Prop :=
  let H := entropy E
  ∃ (Z V W : Finset I) (k : I),
    Z ⊆ U ∧ Z ⊆ V ∧ Z ⊆ W ∧ H V + H W = H (V ∪ W) + H Z ∧
    given H k Z = given H j Z ∧
    given H j V ≤ limit/128 ∧ given H k W ≤ limit/128 ∧
    WalkEntropy.Trip E (insert j Z) k (limit/64)

/-- $h$ is the entropy of a uniform window in natural units.
The constant data include the control. The part is determined once all
window observations and constant data are known. -/
structure ArrayData (S : Finset L) (d : ℕ) (I Ω : Type) [DecidableEq I] [Fintype Ω] where
  law : Experiment I Ω
  part : I
  base : Finset I
  read : Index L d → I
  h : ℝ
  pos : 0 < h

def outside {S : Finset L} (A : ArrayData S d I Ω) (D : Finset (Index L d)) : Finset I :=
  A.base ∪ (((S ×ˢ Finset.univ) \ D).image A.read)

noncomputable def info {S : Finset L} (A : ArrayData S d I Ω) (D : Finset (Index L d)) : ℝ :=
  given (entropy A.law) A.part (outside A D)

structure Test (S : Finset L) (d : ℕ) (I Ω : Type) [DecidableEq I] [Fintype Ω]
    extends ArrayData S d I Ω where
  fixed : info toArrayData ∅ = 0
  uniform : ∀ D ⊆ S ×ˢ Finset.univ,
    entropy law (outside toArrayData D) + D.card * h = entropy law (outside toArrayData ∅)
  reveals : ∀ a ∈ S, 4*d*h ≤ info toArrayData (row d a)
  translate : ∀ D : Finset (Index L d), D.card = d → D.image Prod.fst ⊆ S →
    (D.image Prod.fst).card = d →
    Translation law part (outside toArrayData D) (d*h)

def Tested (S : Finset L) (d : ℕ) : Prop :=
  ∃ (I Ω : Type) (_ : DecidableEq I) (_ : Fintype Ω), Nonempty (Test S d I Ω)

end Lax552819.WindowBound
end

-- Lax552819.InformationTransfer
section
namespace Lax552819.InformationTransfer

open LocalColorings

open scoped Classical

variable {V : Type} {r : ℕ}

abbrev Label (V : Type) (r : ℕ) := V → Fin r

noncomputable def extensionsOf (S : Set V) (Q : Finset (Label V r)) (a : Label V r) := by
  classical
  exact Q.filter (fun e => S.EqOn a e)

/-- Compare the score at a smaller site to the total at the larger one.
The loss from the walk and the mask is at most half the old threshold. -/
def Transfer (S : Set V) (P Q : Finset (Label V r)) (f g : Label V r → ℝ)
    (β u : ℝ) : Prop :=
  ∀ a ∈ P, ScoreComparison.Comparison (extensionsOf S Q a) (f a) g β u

end Lax552819.InformationTransfer
end

-- Lax552819.SiteLabels
section
namespace Lax552819.SiteLabels

open LocalColorings

open scoped Classical

variable {V : Type} [Fintype V] {r : ℕ} (F : SimpleGraph V) (c : Fin r)

abbrev Color (V : Type) (r : ℕ) := V → Fin r

noncomputable def restrictTo (S : Set V) (a : Color V r) : Color V r :=
  fun v => if v ∈ S then a v else c

noncomputable def rows (S : Set V) : Finset (Color V r) :=
  Finset.univ.filter fun a => Proper F S a ∧ restrictTo c S a = a

end Lax552819.SiteLabels
end

-- Lax552819.SiteScores
section
namespace Lax552819.SiteScores

open SiteLabels ColumnMasks ObservationEntropy InformationTransfer

open scoped Classical

variable {V : Type} [Fintype V] {r p A b : ℕ}

structure Numbering (F : SimpleGraph V) (c : Fin r) (p : ℕ) where
  index : Set V → Color V r → Fin p
  label : Set V → Fin p → Option (Color V r)
  pad : Fin p
  none : ∀ S, label S pad = Option.none
  actual : ∀ S : Set V, S.ncard ≤ r → ∀ i a, label S i = some a →
    a ∈ rows F c S ∧ index S a = i
  correct : ∀ S : Set V, S.ncard ≤ r → ∀ a ∈ rows F c S, label S (index S a) = some a

noncomputable def positions {F : SimpleGraph V} {c : Fin r}
    (N : Numbering F c p) (S T : Set V) : Index p :=
  fun i => match N.label T i with
    | none => N.pad
    | some a => N.index S (restrictTo c S a)

def ColumnScore (s : Law p → ℝ) : Prop :=
  ∃ (I Ω : Type) (_ : DecidableEq I) (_ : Fintype Ω)
    (E : Law p → Experiment I Ω) (m : ℕ) (w : Ω → ℝ)
    (data : Ω → Fin m → ColumnMasks.Vector p) (U : Finset I) (j : I) (scale : ℝ),
    (∀ P Q, (E P).read = (E Q).read) ∧
    (∀ P x, (E P).prob x = w x * ∏ i, P.mass (data x i)) ∧
    ∀ P, s P = (entropy (E P) (insert j U) - entropy (E P) U) / scale

structure Experiments (F : SimpleGraph V) (c : Fin r) (tune : NoiseThresholds.Tuning A b p) where
  num : Numbering F c p
  score : Set V → Law p → Color V r → ℝ
  formula : ∀ S : Set V, S.ncard ≤ r → ∀ a ∈ rows F c S, ColumnScore (fun P => score S P a)
  root : ∀ P, (∀ x, P.mass x = 1/2^p) → ∃ a ∈ rows F c ∅, 1/8 ≤ score ∅ P a
  windows : ∀ (S : Set V), S ≠ ∅ → S.ncard ≤ r → ∀ P, Full P tune.ρ →
    WindowBound.Tested ((rows F c S).filter (fun a => tune.β S.ncard ≤ score S P a)) (b+1)
  compare : ∀ (S T : Set V), S ⊆ T → S.ncard < T.ncard → T.ncard ≤ S.ncard+2 →
    T.ncard ≤ r → ∀ P R Q, Full P tune.ρ → Full R (tune.u (T.ncard-1)) →
    Light R (2*tune.θ S.ncard) → Sends (positions num S T) P R Q →
    Transfer S (rows F c S) (rows F c T) (score S P) (score T Q)
      (tune.β S.ncard) (tune.u (T.ncard-1))

end Lax552819.SiteScores
end

-- Lax552819.MatchingConstruction
section
namespace Lax552819.MatchingConstruction

open Widths Algorithms LocalColorings ContractionStages EntropyCut MatchingTables

def toll (d : ℕ) := 8*(4+d)

def bound (d : ℕ) := 128*toll d

def palette (d : ℕ) := 2*bound d

def capacity (d : ℕ) := palette d ^ palette d + 1

abbrev Parameters (d : ℕ) := NoiseThresholds.Tuning (toll d) (bound d) (capacity d)

structure Realizes (F : Graph) (T : Table) (d : ℕ) (tune : Parameters d)
    (s : PointWalks.Seed T) : Prop where
  erase : ∃ (B : ErasureClock.Frame T) (m q : ℕ), Colorable F.edges (palette d) →
    Nonempty (ComparisonClock.Program T B (capacity d) m q)
  estimates : ∀ f, PointWalks.Small T d f → PointWalks.Middle T s f →
    ∃ c : Fin (palette d), Nonempty (SiteScores.Experiments F.edges c tune)

axiom construction (d : ℕ) (hd : 4 ≤ d) (tune : Parameters d) :
    ∃ f : Graph → ArmCatalogue.Book, Poly Graph.bits ArmCatalogue.Book.bits f ∧
      ∀ F, ∃ s, Realizes F (f F).table d tune s

end Lax552819.MatchingConstruction
end
