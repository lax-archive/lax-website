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

open Lax185574.PartialGraphs Lax185574.ConstructionSequences Lax185574.ConstructionWidth

open Lax228581.TwinWidth Lax429075.Encoding Lax434930.PolynomialTime

structure Graph where
  n : ℕ
  nonempty : 0 < n
  edges : SimpleGraph (Fin n)

end Lax552819.Widths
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

def Refines {V : Type} (P Q : Blocks V) : Prop := ∀ A ∈ P, ∃ B ∈ Q, A ⊆ B

variable {V : Type} [Fintype V] [DecidableEq V]

end Lax552819.ContractionStages
end

-- Lax552819.SparseRounds
section
namespace Lax552819.SparseRounds

open Widths ContractionStages Lax228581.TwinWidth

variable {V : Type} [DecidableEq V]

/-- The old parts meeting the external neighborhood of $C$. -/
noncomputable def contacts (G : SimpleGraph V) (P : Blocks V) (C : Finset V) : Blocks V := by
  classical
  exact P.filter fun B => ∃ x ∈ C, ∃ y ∈ B, y ∉ C ∧ G.Adj x y

def Round (G : SimpleGraph V) (P Q : Blocks V) : Prop :=
  Partition Q ∧ Refines P Q ∧ ∀ C ∈ Q, C ∉ P →
    (contacts G P C).card ≤ 4 ∧
    ∀ A ∈ P, A ⊆ C → ∀ B ∈ P, B ⊆ C → A ≠ B →
      (∃ x ∈ A, ∃ y ∈ B, G.Adj x y) → A ∪ B = C

end Lax552819.SparseRounds
end

-- Lax552819.MatchingRounds
section
namespace Lax552819.MatchingRounds

open ContractionStages SparseRounds

variable {V X M : Type}

abbrev Arm (X : Type) := X × Fin 3

abbrev Place (X M : Type) := X ⊕ Arm X ⊕ M

def arm (c : X → ℕ) (p : Arm X) : Arm ℕ := (c p.1,p.2)

structure Stage (X M : Type) where
  point : X → ℕ
  group : M → ℕ

variable {G : SimpleGraph V}

def LegalAt (endpt : M → Bool → Arm X) (s : Stage X M) : Prop :=
  (∀ m n i j, arm s.point (endpt m i) = arm s.point (endpt n j) →
    s.group m = s.group n) ∧
  ∀ m i, ∃ f : Bool → Arm ℕ, ∀ n, s.group n = s.group m →
    ∃ j, arm s.point (endpt n i) = f j

def EraseAt (endpt : M → Bool → Arm X) (s t : Stage X M) : Prop :=
  LegalAt endpt s ∧ LegalAt endpt t ∧
  (∀ x y, s.point x = s.point y → t.point x = t.point y) ∧
  (∀ m n, s.group m = s.group n → t.group m = t.group n) ∧
  ∀ x, ∃ f : Bool → ℕ, ∀ y, t.point y = t.point x → ∃ i, s.point y = f i

variable [Fintype V] [DecidableEq V]

noncomputable def classes {C : Type} (f : V → C) : Blocks V := by
  classical
  exact Finset.univ.image fun x => Finset.univ.filter fun y => f y = f x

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

def Routed {V : Type} (G : SimpleGraph V) (t N : ℕ) (f : V → Name) : Prop :=
  (∀ v, ∃ b i x y, i ≤ N ∧ f v = addr t b i x y) ∧
  ∀ ⦃v w⦄, G.Adj v w → f v = f w ∨ Link t N (f v) (f w) ∨ Link t N (f w) (f v)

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

def Supported {V : Type} (G : SimpleGraph V) (s : V → Site) : Prop :=
  (∀ x, (s x).2.1 = 0 → (s x).2.2 = 0) ∧
  ∀ ⦃x y⦄, G.Adj x y → Compatible (s x) (s y)

end Lax552819.Attachments
end

-- Lax552819.Algorithms
section
namespace Lax552819.Algorithms
end Lax552819.Algorithms
end

-- Lax552819.SiteContraction
section
namespace Lax552819.SiteContraction

open MatchingRounds SparseRounds

variable {X M V : Type}

def Closed (e : M → Bool → Arm X) (s : Stage X M) : Prop :=
  (∀ m n i j, arm s.point (e m i) = arm s.point (e n j) →
    s.group m = s.group n ∧ i = j) ∧
  ∀ m n, s.group m = s.group n → ∀ i, arm s.point (e m i) = arm s.point (e n i)

def site (e : M → Bool → Arm X) (c : X → ℕ) : Place X M → ℕ
  | .inl x => c x
  | .inr (.inl p) => c p.1
  | .inr (.inr m) => c (e m false).1

end Lax552819.SiteContraction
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

def place (v : Fin T.graph.n) : Place ℕ (Fin T.m) :=
  if v.val < T.n then .inl v.val
  else if upper : v.val < 4*T.n then .inr (.inl (plate (v.val-T.n)))
  else .inr (.inr ⟨v.val-4*T.n,by have h : v.val < 4*T.n+T.m := v.isLt; omega⟩)

def start : Stage ℕ (Fin T.m) := ⟨id,Fin.val⟩

def Run : Prop :=
  ∃ t : Stage ℕ (Fin T.m),
    Relation.ReflTransGen (EraseAt T.endpt) T.start t ∧
    SiteContraction.Closed T.endpt t ∧
    Relation.ReflTransGen (Round T.graph.edges)
      (classes (SiteContraction.site T.endpt t.point ∘ T.place)) {Finset.univ}

end Table

end Lax552819.MatchingTables
end

-- Lax552819.VisibleSteps
section
namespace Lax552819.VisibleSteps

open MatchingTables MatchingRounds SparseRounds

variable (T : Table)

def Common (c : ℕ → ℕ) (key : Fin T.m → ℕ) : Prop :=
  ∀ m n i j, arm c (T.endpt m i) = arm c (T.endpt n j) → key m = key n

def Fits (c : ℕ → ℕ) : Prop :=
  ∃ (key : Fin T.m → ℕ) (bit : Fin T.m → Bool → Bool),
    Common T c key ∧ ∀ m n i, key m = key n → bit m i = bit n i →
      arm c (T.endpt m i) = arm c (T.endpt n i)

def Forget (c d : ℕ → ℕ) : Prop :=
  (∀ x y, c x = c y → d x = d y) ∧
  (∃ bit : ℕ → Bool, ∀ x y, d x = d y → bit x = bit y → c x = c y) ∧
  Fits T d

def Visible : Prop :=
  ∃ t : Stage ℕ (Fin T.m), Relation.ReflTransGen (Forget T) id t.point ∧
    SiteContraction.Closed T.endpt t ∧
    ∃ (a N : ℕ) (s : Fin T.graph.n → Attachments.Site), 0 < N ∧ a ≤ N ∧
      RoutingLayers.Routed T.graph.edges a N (Prod.fst ∘ s) ∧
      Attachments.Supported T.graph.edges s ∧
      classes (SiteContraction.site T.endpt t.point ∘ T.place) = classes s

axiom schedule (T : Table) (start : LegalAt T.endpt T.start) (h : Visible T) : T.Run

end Lax552819.VisibleSteps
end
