-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.List.Basic
import Mathlib.Algebra.Group.Action.Defs
import Mathlib.Algebra.Group.Nat.Defs
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Finite.Card
import Mathlib.Data.Fintype.Card
import Mathlib.Data.List.FinRange
import Mathlib.Data.List.OfFn
import Mathlib.Data.Set.Lattice
import Mathlib.Logic.Equiv.Fin.Basic
import Mathlib.ModelTheory.Complexity
import Mathlib.ModelTheory.Order
import Mathlib.ModelTheory.Semantics
import Mathlib.ModelTheory.Syntax
import Mathlib.Tactic.FinCases

-- Lax904597.Problems
section
namespace Lax904597.Problems

open FirstOrder FirstOrder.Language

/-- A decision problem: an isomorphism-closed property of `L`-structures,
whose yes-instances are the `L`-structures satisfying it. -/
structure DecisionProblem (L : Language.{0, 0}) [L.IsRelational] where
  /-- The predicate: `P A` (through the function coercion) states that the
  structure `A` is a yes-instance. -/
  Holds : ∀ (A : Type) [L.Structure A], Prop
  /-- Decision problems do not distinguish isomorphic structures. -/
  iso_invariant : ∀ {A B : Type} [L.Structure A] [L.Structure B],
    (A ≃[L] B) → (Holds A ↔ Holds B)

namespace DecisionProblem

variable {L : Language.{0, 0}} [L.IsRelational]

instance instCoeFun : CoeFun (DecisionProblem L) fun _ => ∀ (A : Type) [L.Structure A], Prop :=
  ⟨Holds⟩

end DecisionProblem

end Lax904597.Problems
end

-- Lax485149.Complement
section
namespace Lax485149
end Lax485149

namespace Lax485149.Complement
end Lax485149.Complement

namespace Lax485149.Complement.DecisionProblem
end Lax485149.Complement.DecisionProblem
end

-- Lax904597.SecondOrder
section
namespace Lax904597.SecondOrder.SORealize
end Lax904597.SecondOrder.SORealize

namespace Lax904597.SecondOrder.soLang
end Lax904597.SecondOrder.soLang

namespace Lax904597.SecondOrder

open FirstOrder FirstOrder.Language Lax904597.Problems

/-- A second-order quantifier block: finitely many relation variables, with
given arities. The index type is arbitrary rather than an initial segment of
`ℕ`, so that constructions on blocks can build their natural index types. -/
structure SOBlock : Type 1 where
  /-- The index type of the relation variables of the block. -/
  ι : Type
  /-- A block has finitely many relation variables. -/
  [ιFinite : Finite ι]
  /-- The arity of each relation variable. -/
  arity : ι → ℕ

attribute [instance] SOBlock.ιFinite

/-- The relational vocabulary of a block: one relation symbol per relation
variable. -/
def SOBlock.lang (B : SOBlock) : Language :=
  ⟨fun _ => Empty, fun n => {i : B.ι // B.arity i = n}⟩

instance instIsRelationalLang (B : SOBlock) : IsRelational B.lang :=
  fun _ => ⟨fun f => Empty.elim f⟩

/-- An assignment of actual relations on a universe `A` to the relation
variables of a block. -/
def SOBlock.Assignment (B : SOBlock) (A : Type) : Type :=
  ∀ i : B.ι, (Fin (B.arity i) → A) → Prop

variable {L : Language.{0, 0}}

end Lax904597.SecondOrder
end

-- Lax485149.SecondOrderAtoms
section
namespace Lax485149.SecondOrderAtoms

open Lax904597.SecondOrder

open FirstOrder

open Language Structure

/-- An atom `R i (x_{f 0}, …)` in the relation variables of a block, with
arguments read from `k` universally quantified first-order variables. -/
structure SOAtom (B : SOBlock) (k : ℕ) where
  /-- The relation variable of the block the atom is about. -/
  idx : B.ι
  /-- The arguments, as indices among the `k` universally quantified
  variables. -/
  args : Fin (B.arity idx) → Fin k

variable {B : SOBlock} {k : ℕ}

/-- The truth value of a second-order atom under an assignment of the block
and a valuation of the universally quantified variables. -/
def SOAtom.Holds {A : Type} (a : SOAtom B k) (ρ : B.Assignment A) (v : Fin k → A) : Prop :=
  ρ a.idx fun j => v (a.args j)

end Lax485149.SecondOrderAtoms
end

-- Lax904597.Interpretations
section
namespace Lax904597.Interpretations.FOReduction
end Lax904597.Interpretations.FOReduction

namespace Lax904597.Interpretations.OrderedFOReduction
end Lax904597.Interpretations.OrderedFOReduction

namespace Lax904597.Interpretations

open FirstOrder FirstOrder.Language Lax904597.Problems

/-- A tagged `dim`-dimensional first-order interpretation of `L'` in `L`:
the defining `L`-formula of each relation symbol of `L'`, for each tuple of
tags; the free variable `(i, j)` is the `j`-th coordinate of the `i`-th
argument tuple. -/
structure FOInterpretation (L L' : Language.{0, 0}) (Tag : Type) (dim : ℕ) where
  /-- The defining `L`-formula of each relation symbol of `L'`, for each tuple
  of tags; the free variable `(i, j)` is the `j`-th coordinate of the `i`-th
  argument tuple. -/
  relFormula : ∀ {n : ℕ}, L'.Relations n → (Fin n → Tag) → L.Formula (Fin n × Fin dim)

namespace FOInterpretation

variable {L L' : Language.{0, 0}} {Tag : Type} {dim : ℕ}

/-- The universe of the structure interpreted in `A`: tagged `dim`-tuples. -/
protected def Map (_I : FOInterpretation L L' Tag dim) (A : Type) : Type :=
  Tag × (Fin dim → A)

variable (I : FOInterpretation L L' Tag dim) (A : Type) [L.Structure A]

/-- The `L'`-structure interpreted in the `L`-structure `A`. -/
instance mapStructure [L'.IsRelational] : L'.Structure (I.Map A) where
  funMap f := isEmptyElim f
  RelMap R xs := (I.relFormula R fun i => (xs i).1).Realize fun p => (xs p.1).2 p.2

end FOInterpretation

section Ordered

variable (L : Language.{0, 0}) (A : Type) [L.Structure A] [LE A]

/-- A linearly ordered `L`-structure is a structure over the ordered expansion
`L.sum Language.order`, interpreting the order symbol as `≤`. -/
instance sumOrderStructure : (L.sum Language.order).Structure A :=
  letI := orderStructure (M := A)
  inferInstance

instance sumOrderOrderedStructure : (L.sum Language.order).OrderedStructure A :=
  ⟨fun _ => Iff.rfl⟩

end Ordered

end Lax904597.Interpretations
end

-- Lax535992.HornFragment
section
namespace Lax535992.HornFragment

open Lax485149.SecondOrderAtoms Lax904597.Problems Lax904597.SecondOrder

open FirstOrder

open Language Structure

/-- A Horn clause over the input vocabulary `L` and the block `B`, with `k`
universally quantified first-order variables: an arbitrary first-order guard
over `L` and a list of second-order body atoms imply the head atom – or `⊥`,
when the head is `none` (a *goal* clause). -/
structure HornClause (L : Language.{0, 0}) (B : SOBlock) (k : ℕ) where
  /-- The first-order guard, over the input vocabulary alone. -/
  guard : L.Formula (Fin k)
  /-- The body: second-order atoms, all of them positive. -/
  body : List (SOAtom B k)
  /-- The head: a second-order atom, or `none` for a goal clause. -/
  head : Option (SOAtom B k)

/-- An SO-Horn kernel, as data: a finite conjunction of Horn clauses, each
implicitly universally quantified over the same `k` first-order variables. -/
abbrev HornProgram (L : Language.{0, 0}) (B : SOBlock) (k : ℕ) : Type :=
  List (HornClause L B k)

section Semantics

variable {L : Language.{0, 0}} {B : SOBlock} {k : ℕ} {A : Type} [L.Structure A]

/-- The truth value of the head of a clause: `False` for a goal clause. -/
def HornClause.HeadHolds (c : HornClause L B k) (ρ : B.Assignment A)
    (v : Fin k → A) : Prop :=
  c.head.elim False fun h => h.Holds ρ v

/-- A Horn clause holds at a valuation when its guard and all its body atoms
force its head. -/
def HornClause.Holds (c : HornClause L B k) (ρ : B.Assignment A) (v : Fin k → A) :
    Prop :=
  (c.guard.Realize v ∧ ∀ a ∈ c.body, a.Holds ρ v) → c.HeadHolds ρ v

/-- An assignment satisfies a program when every clause holds at every
valuation of the universally quantified variables. -/
def HornProgram.Holds (prog : HornProgram L B k) (ρ : B.Assignment A) : Prop :=
  ∀ v : Fin k → A, ∀ c ∈ prog, c.Holds ρ v

end Semantics

/-- A decision problem is *SO-Horn definable* if, on nonempty finite *ordered*
structures, it is defined by an existential second-order sentence with a Horn
kernel: there is a block of relation variables and a Horn program over the
ordered expansion of the vocabulary such that the yes-instances are exactly
the structures admitting a satisfying assignment. A single block suffices,
since existential second-order quantifiers merge.

The guards live over `L.sum Language.order`, and the equivalence is required
for *every* linear order on `A`: since the problem itself does not see the
order, this is order-invariant SO-Horn definability. -/
def SigmaSOHornDefinable {L : Language.{0, 0}} [L.IsRelational] (P : DecisionProblem L) : Prop :=
  ∃ (B : SOBlock) (k : ℕ) (prog : HornProgram (L.sum Language.order) B k),
    ∀ (A : Type) [L.Structure A] [LinearOrder A] [Finite A] [Nonempty A],
      P A ↔ ∃ ρ : B.Assignment A, prog.Holds ρ

end Lax535992.HornFragment
end

-- Lax904597.Relativized
section
namespace Lax904597.Relativized

open FirstOrder FirstOrder.Language Lax904597.Problems Lax904597.Interpretations

/-- A relativized interpretation: an interpretation together with the domain
formula of each tag. -/
structure RelFOInterpretation (L L' : Language.{0, 0}) (Tag : Type) (dim : ℕ)
    extends FOInterpretation L L' Tag dim where
  /-- The domain formula of each tag: a tagged tuple `(t, ā)` belongs to the
  target universe iff `domFormula t` holds of `ā`. -/
  domFormula : Tag → L.Formula (Fin dim)

namespace RelFOInterpretation

variable {L L' : Language.{0, 0}} {Tag : Type} {dim : ℕ}

variable (I : RelFOInterpretation L L' Tag dim) (A : Type) [L.Structure A]

/-- The universe of the relativized interpretation in `A`: the tagged tuples
whose coordinates satisfy their tag's domain formula. -/
protected def MapRel : Type :=
  {x : Tag × (Fin dim → A) // (I.domFormula x.1).Realize x.2}

/-- The `L'`-structure interpreted on the definable subset. -/
instance mapRelStructure [L'.IsRelational] : L'.Structure (I.MapRel A) where
  funMap f := isEmptyElim f
  RelMap R xs := (I.relFormula R fun i => (xs i).1.1).Realize fun p => (xs p.1).1.2 p.2

end RelFOInterpretation

/-- A relativized ordered first-order reduction from `P` to `Q`. -/
structure RelOrderedFOReduction {L L' : Language.{0, 0}} [L.IsRelational] [L'.IsRelational]
    (P : DecisionProblem L) (Q : DecisionProblem L') where
  /-- The tags used by the underlying interpretation. -/
  Tag : Type
  /-- Tags are finite, so that finite structures map to finite structures. -/
  [tagFinite : Finite Tag]
  /-- The dimension of the underlying interpretation. -/
  dim : ℕ
  /-- The underlying relativized interpretation, over the ordered expansion. -/
  toRelInterpretation : RelFOInterpretation (L.sum Language.order) L' Tag dim
  /-- The definable domain is inhabited: some tagged tuple satisfies its tag's
  domain formula. -/
  dom_nonempty : ∀ (A : Type) [L.Structure A] [LinearOrder A] [Finite A] [Nonempty A],
    ∃ (t : Tag) (w : Fin dim → A), (toRelInterpretation.domFormula t).Realize w
  /-- Yes-instances map exactly to yes-instances, whatever the linear order. -/
  correct : ∀ (A : Type) [L.Structure A] [LinearOrder A] [Finite A] [Nonempty A],
    P A ↔ Q (toRelInterpretation.MapRel A)

end Lax904597.Relativized
end

-- Lax904597.Classes
section
namespace Lax904597.Classes

open FirstOrder FirstOrder.Language

open Lax904597.Problems Lax904597.Interpretations Lax904597.Relativized Lax904597.SecondOrder

/-- A complexity class: a membership predicate and a hardness predicate on
decision problems, over arbitrary relational vocabularies. -/
structure ComplexityClass where
  /-- The problems belonging to the class. -/
  Mem : ∀ {L : Language.{0, 0}} [L.IsRelational], DecisionProblem L → Prop
  /-- The problems every problem of the class reduces to. -/
  Hard : ∀ {L : Language.{0, 0}} [L.IsRelational], DecisionProblem L → Prop

variable {L : Language.{0, 0}} [L.IsRelational]

/-- Cofinal hardness for a collection of problems: every problem of the
collection reduces to every relational problem that `P` reduces to. -/
def CofinalHard (Mem : ∀ {L₀ : Language.{0, 0}} [L₀.IsRelational], DecisionProblem L₀ → Prop)
    (P : DecisionProblem L) : Prop :=
  ∀ {L' : Language.{0, 0}} [L'.IsRelational] (S : DecisionProblem L'),
    Nonempty (RelOrderedFOReduction P S) →
      ∀ {L'' : Language.{0, 0}} [L''.IsRelational] (Q : DecisionProblem L''),
        Mem Q → Nonempty (RelOrderedFOReduction Q S)

/-- The class with the given membership and cofinal hardness. -/
def ComplexityClass.ofMem
    (Mem : ∀ {L₀ : Language.{0, 0}} [L₀.IsRelational], DecisionProblem L₀ → Prop) :
    ComplexityClass where
  Mem P := Mem P
  Hard P := CofinalHard Mem P

end Lax904597.Classes
end

-- Lax535992.ClassPTIME
section
namespace Lax535992.ClassPTIME

open Lax904597.Problems Lax904597.Classes Lax485149.Complement Lax535992.HornFragment

/-- **PTIME**: the class of the SO-Horn definable problems, with cofinal
hardness. -/
def PTIME : ComplexityClass :=
  ComplexityClass.ofMem fun P => SigmaSOHornDefinable P

end Lax535992.ClassPTIME
end

-- Lax751879.OrderedStructures
section
namespace Lax751879.OrderedStructures

abbrev Vocabulary := List Nat

/-- Relation symbols are numbered in the order of the vocabulary. -/
abbrev Symbol (σ : Vocabulary) := Fin σ.length

structure OrderedStructure (σ : Vocabulary) where
  size : Nat
  relation : (r : Symbol σ) → (Fin (σ.get r) → Fin size) → Bool

structure PointedStructure (σ : Vocabulary) (k : Nat) where
  structureValue : OrderedStructure σ
  tuple : Fin k → Fin structureValue.size

abbrev Query (σ : Vocabulary) (k : Nat) := PointedStructure σ k → Prop

end Lax751879.OrderedStructures
end

-- Lax751879.FixedPointSyntax
section
namespace Lax751879.FixedPointSyntax

open Lax751879.OrderedStructures

inductive RawFormula (σ : Vocabulary) : Nat → List Nat → Type
  | truth {m ρ} : RawFormula σ m ρ
  | equal {m ρ} (x y : Fin m) : RawFormula σ m ρ
  | less {m ρ} (x y : Fin m) : RawFormula σ m ρ
  | relation {m ρ} (r : Symbol σ) (args : Fin (σ.get r) → Fin m) :
      RawFormula σ m ρ
  | variable {m ρ} (r : Fin ρ.length) (args : Fin (ρ.get r) → Fin m) :
      RawFormula σ m ρ
  | neg {m ρ} (φ : RawFormula σ m ρ) : RawFormula σ m ρ
  | conj {m ρ} (φ ψ : RawFormula σ m ρ) : RawFormula σ m ρ
  | exists' {m ρ} (φ : RawFormula σ (m + 1) ρ) : RawFormula σ m ρ
  | lfp {m ρ} (k : Nat) (body : RawFormula σ (k + m) (k :: ρ))
      (args : Fin k → Fin m) : RawFormula σ m ρ

/-- Every occurrence of `r` has the required polarity. `true` means positive. -/
def RawFormula.positiveAt {σ : Vocabulary} {m : Nat} {ρ : List Nat}
    (φ : RawFormula σ m ρ) (r : Fin ρ.length) (polarity : Bool) : Prop :=
  match φ with
  | .truth | .equal _ _ | .less _ _ | .relation _ _ => True
  | .variable s _ => s = r → polarity = true
  | .neg ψ => ψ.positiveAt r (!polarity)
  | .conj ψ χ => ψ.positiveAt r polarity ∧ χ.positiveAt r polarity
  | .exists' ψ => ψ.positiveAt r polarity
  | .lfp _ body _ => body.positiveAt r.succ polarity

/-- Every fixed-point binder has a positive defining body. -/
def RawFormula.Admissible {σ : Vocabulary} {m : Nat} {ρ : List Nat}
    (φ : RawFormula σ m ρ) : Prop :=
  match φ with
  | .truth | .equal _ _ | .less _ _ | .relation _ _ | .variable _ _ => True
  | .neg ψ | .exists' ψ => ψ.Admissible
  | .conj ψ χ => ψ.Admissible ∧ χ.Admissible
  | .lfp _ body _ => body.Admissible ∧ body.positiveAt 0 true

abbrev Formula (σ : Vocabulary) (m : Nat) :=
  {φ : RawFormula σ m [] // φ.Admissible}

end Lax751879.FixedPointSyntax
end

-- Lax751879.LeastFixedPoints
section
namespace Lax751879.LeastFixedPoints.stage
end Lax751879.LeastFixedPoints.stage

namespace Lax751879.LeastFixedPoints

def leastFixedPoint {α : Type} (F : Set α → Set α) : Set α :=
  sInf {R | F R ⊆ R}

end Lax751879.LeastFixedPoints
end

-- Lax751879.FixedPointSemantics
section
namespace Lax751879.FixedPointSemantics

open Lax751879.OrderedStructures Lax751879.FixedPointSyntax

open Lax751879.LeastFixedPoints

abbrev RelationEnv (n : Nat) (ρ : List Nat) :=
  (r : Fin ρ.length) → Set (Fin (ρ.get r) → Fin n)

def extend {n k : Nat} {ρ : List Nat} (R : Set (Fin k → Fin n))
    (η : RelationEnv n ρ) : RelationEnv n (k :: ρ) :=
  Fin.cons R η

def eval {σ : Vocabulary} {m : Nat} {ρ : List Nat}
    (φ : RawFormula σ m ρ) (A : OrderedStructure σ)
    (v : Fin m → Fin A.size) (η : RelationEnv A.size ρ) : Prop :=
  match φ with
  | .truth => True
  | .equal x y => v x = v y
  | .less x y => v x < v y
  | .relation r args => A.relation r (v ∘ args) = true
  | .variable r args => η r (v ∘ args)
  | .neg ψ => ¬ eval ψ A v η
  | .conj ψ χ => eval ψ A v η ∧ eval χ A v η
  | .exists' ψ => ∃ a, eval ψ A (Fin.cons a v) η
  | .lfp _ body args =>
      leastFixedPoint (fun R => {a | eval body A (Fin.append a v) (extend R η)})
        (v ∘ args)

def Satisfies {σ : Vocabulary} {k : Nat} (A : PointedStructure σ k)
    (φ : Formula σ k) : Prop :=
  eval φ.val A.structureValue A.tuple (fun r => Fin.elim0 r)

def Definable {σ : Vocabulary} {k : Nat} (Q : Query σ k) : Prop :=
  ∃ φ : Formula σ k, ∀ A, Q A ↔ Satisfies A φ

end Lax751879.FixedPointSemantics
end

-- Lax751879.StructureEncoding
section
namespace Lax751879.StructureEncoding
end Lax751879.StructureEncoding

namespace Lax751879.StructureEncoding.tuples
end Lax751879.StructureEncoding.tuples
end

-- Lax988886.FiniteStructures
section
namespace Lax988886.FiniteStructures.Isomorphism
end Lax988886.FiniteStructures.Isomorphism

namespace Lax988886.FiniteStructures

abbrev Vocabulary := Lax751879.OrderedStructures.Vocabulary

abbrev Structure := Lax751879.OrderedStructures.OrderedStructure

abbrev Property (σ : Vocabulary) := Structure σ → Prop

end Lax988886.FiniteStructures
end

-- Lax832283.StringProblems
section
namespace Lax832283.StringProblems

open Lax751879.OrderedStructures Lax904597.Problems Lax988886.FiniteStructures

open FirstOrder

/-- An enumeration of the relation symbols of `L`, listing their arities. -/
structure FinVocab (L : Language.{0, 0}) where
  /-- The arities of the symbols, in the order of the enumeration. -/
  σ : List ℕ
  /-- The symbol of a given number, with its arity. -/
  sym : Fin σ.length ≃ Σ n, L.Relations n
  /-- The list records the arity of each symbol. -/
  arity_sym : ∀ i, (sym i).1 = σ.get i

namespace FinVocab

variable {L : Language.{0, 0}}

variable (V : FinVocab L)

/-- The number of a given symbol. -/
def toSym {n : ℕ} (R : L.Relations n) : Fin V.σ.length :=
  V.sym.symm ⟨n, R⟩

end FinVocab

open FirstOrder Language Structure

variable {L : Language.{0, 0}}

/-- Read a table of the archive's formalism as a structure of the library. -/
@[reducible]
def ofOrdered [L.IsRelational] (V : FinVocab L) (S : OrderedStructure V.σ) :
    L.Structure (Fin S.size) where
  funMap f := isEmptyElim f
  RelMap {n} R v := S.relation (V.toSym R) (v ∘ Fin.cast
    (show V.σ.get (V.toSym R) = n by rw [← V.arity_sym, FinVocab.toSym, Equiv.apply_symm_apply]))
    = true

/-- A decision problem of the library, as a property of the archive's structures. The
empty structure is a no-instance. -/
def toProperty [L.IsRelational] (V : FinVocab L) (P : DecisionProblem L) :
    Property V.σ :=
  fun S => 0 < S.size ∧ @DecisionProblem.Holds L _ P (Fin S.size) (ofOrdered V S)

/-- A decision problem of the library, as a Boolean query on ordered structures. -/
def toQuery [L.IsRelational] (V : FinVocab L) (P : DecisionProblem L) : Query V.σ 0 :=
  fun S => toProperty V P S.structureValue

end Lax832283.StringProblems
end

-- Lax988886.ExistentialSecondOrder
section
namespace Lax988886.ExistentialSecondOrder
end Lax988886.ExistentialSecondOrder

namespace Lax988886.ExistentialSecondOrder.FirstOrder
end Lax988886.ExistentialSecondOrder.FirstOrder

namespace Lax988886.ExistentialSecondOrder.Sentence
end Lax988886.ExistentialSecondOrder.Sentence

namespace Lax988886.ExistentialSecondOrder.FirstOrder.conj
end Lax988886.ExistentialSecondOrder.FirstOrder.conj

namespace Lax988886.ExistentialSecondOrder.FirstOrder.equal
end Lax988886.ExistentialSecondOrder.FirstOrder.equal

namespace Lax988886.ExistentialSecondOrder.FirstOrder.eval
end Lax988886.ExistentialSecondOrder.FirstOrder.eval

namespace Lax988886.ExistentialSecondOrder.FirstOrder.exists'
end Lax988886.ExistentialSecondOrder.FirstOrder.exists'

namespace Lax988886.ExistentialSecondOrder.FirstOrder.neg
end Lax988886.ExistentialSecondOrder.FirstOrder.neg

namespace Lax988886.ExistentialSecondOrder.FirstOrder.relation
end Lax988886.ExistentialSecondOrder.FirstOrder.relation

namespace Lax988886.ExistentialSecondOrder.FirstOrder.truth
end Lax988886.ExistentialSecondOrder.FirstOrder.truth

namespace Lax988886.ExistentialSecondOrder.FirstOrder.variable
end Lax988886.ExistentialSecondOrder.FirstOrder.variable
end

-- Lax832283.LogicalBridge
section
namespace Lax832283.LogicalBridge

open FirstOrder Lax904597.Problems Lax904597.Classes Lax535992.ClassPTIME

open Lax832283.StringProblems

/-- PTIME, against the FO(LFP) of the Immerman–Vardi entry. -/
axiom mem_PTIME_iff_definable {L : Language.{0, 0}} [L.IsRelational] (V : FinVocab L)
    (P : DecisionProblem L) :
    PTIME.Mem P ↔ Lax751879.FixedPointSemantics.Definable (toQuery V P)

end Lax832283.LogicalBridge
end
