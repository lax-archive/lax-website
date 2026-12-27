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

/-- Values outside the domain are irrelevant. Different labels must
differ on the domain. -/
def Valid (F : SimpleGraph V) (S : Set V) (P : Finset (V → Fin r)) : Prop :=
  (∀ a ∈ P, Proper F S a) ∧
  (∀ a ∈ P, ∀ b ∈ P, S.EqOn a b → a = b)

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

-- Lax552819.Algorithms
section
namespace Lax552819.Algorithms
end Lax552819.Algorithms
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

-- Lax552819.ScorePath
section
namespace Lax552819.ScorePath

open ObservationEntropy

/-- The fixed part of an outcome's probability accounts for the uniform
auxiliary strings. Each of the remaining factors is affine in $t$. -/
def Interpolated (score : unitInterval → ℝ) : Prop :=
  ∃ (I Ω : Type) (_ : DecidableEq I) (_ : Fintype Ω)
    (P : unitInterval → Experiment I Ω) (n : ℕ) (w : Ω → ℝ)
    (left right : Ω → Fin n → ℝ) (A : Finset I) (j : I) (scale : ℝ),
    (∀ t, (P t).read = (P 0).read) ∧
    (∀ t x, (P t).prob x = w x * ∏ i, ((1-(t:ℝ)) * left x i + (t:ℝ) * right x i)) ∧
    ∀ t, score t = (entropy (P t) (insert j A) - entropy (P t) A) / scale

end Lax552819.ScorePath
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

/-- A law encodes the distribution of one column. Only admissible laws
at sites reached in at most $2b$ additions are used. -/
structure Estimates (F : SimpleGraph V) (r : ℕ) {A b p : ℕ} (tune : NoiseThresholds.Tuning A b p) where
  Law : Type
  labels : Set V → Finset (Label V r)
  admissible : ℕ → Set V → Law → Prop
  score : Set V → Law → Label V r → ℝ
  root : ∃ μ, admissible 0 ∅ μ ∧ ∃ a ∈ labels ∅, tune.β 0 ≤ score ∅ μ a
  tests : ∀ j S μ, admissible j S μ →
    Valid F S (labels S) ∧ (labels S).card ≤ p ∧
    ((S = ∅ ∧ 0 < b) ∨
      WindowBound.Tested ((labels S).filter (fun a => tune.β j ≤ score S μ a)) (b+1))
  next : ℕ → Set V → Law → V → Law
  add : ∀ j S μ, admissible j S μ → j < 2*b → ∀ v ∉ S,
    let ν := next j S μ v
    admissible (j+1) (insert v S) ν ∧
    Transfer S (labels S) (labels (insert v S)) (score S μ) (score (insert v S) ν) (tune.β j) (tune.u j)
  pair : ∀ j S μ, admissible j S μ → j+2 ≤ 2*b → ∀ v ∉ S, ∀ w ∉ S, v ≠ w →
    let T := insert v (insert w S)
    ∃ path : unitInterval → Law,
      path 0 = next (j+1) (insert v S) (next j S μ v) w ∧
      path 1 = next (j+1) (insert w S) (next j S μ w) v ∧
      (∀ a ∈ labels T, ScorePath.Interpolated (fun t => score T (path t) a)) ∧
      ∀ t, admissible (j+2) T (path t) ∧
        Transfer S (labels S) (labels T) (score S μ) (score T (path t)) (tune.β j) (tune.u (j+1))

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

axiom estimates {V : Type} [Fintype V] {r p A b : ℕ} (F : SimpleGraph V) (c : Fin r)
    (tune : NoiseThresholds.Tuning A b p) (depth : r = 2*b) (hp : 2 ≤ p)
    (size : r^r ≤ p) (h : Experiments F c tune) : Nonempty (Estimates F r tune)

end Lax552819.SiteScores
end
