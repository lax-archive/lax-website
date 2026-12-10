-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.List.Basic
import Mathlib.Algebra.Group.Action.Defs
import Mathlib.Algebra.Group.Nat.Defs
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Finite.Card
import Mathlib.Data.Fintype.Card
import Mathlib.Data.List.FinRange
import Mathlib.Data.List.OfFn
import Mathlib.Data.Set.Lattice
import Mathlib.Logic.Equiv.Fin.Basic
import Mathlib.Logic.Function.Iterate
import Mathlib.Logic.Relation
import Mathlib.ModelTheory.Complexity
import Mathlib.ModelTheory.Order
import Mathlib.ModelTheory.Semantics
import Mathlib.ModelTheory.Syntax
import Mathlib.SetTheory.Cardinal.Finite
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

-- Lax904597.Interpretations
section
namespace Lax904597.Interpretations
end Lax904597.Interpretations

namespace Lax904597.Interpretations.FOInterpretation
end Lax904597.Interpretations.FOInterpretation

namespace Lax904597.Interpretations.FOReduction
end Lax904597.Interpretations.FOReduction

namespace Lax904597.Interpretations.OrderedFOReduction
end Lax904597.Interpretations.OrderedFOReduction
end

-- Lax485149.TransitiveClosure
section
namespace Lax485149.TransitiveClosure

open Lax904597.Problems

open FirstOrder

open Language

/-- A single-`TC` definition: the transition formula of a graph on `k`-tuples,
together with formulas for the admissible start and end tuples. All three are
first-order over the ordered expansion of the vocabulary, so that they may
mention the linear order, as the ordered setting of the capture theorem
allows. -/
structure TCSpec (L : Language.{0, 0}) where
  /-- The *modes*: a finite amount of state the walk carries besides its tuple
  of elements. Tuples of elements cannot hold finite data of their own – a
  one-element universe has only one tuple – so, exactly as tags replace the
  order-encoded sorts of a textbook interpretation in `FOInterpretation`, a
  mode carries what the tuple cannot. -/
  Mode : Type
  /-- Modes are finite. -/
  [modeFinite : Finite Mode]
  /-- The arity: the walk runs on `k`-tuples of elements. -/
  k : ℕ
  /-- The transition formula, one per pair of modes, with two `k`-tuples of
  free variables: the current tuple on the left, the next one on the right. -/
  step : Mode → Mode → (L.sum Language.order).Formula (Fin k ⊕ Fin k)
  /-- The formula defining the admissible starting tuples, per mode. -/
  src : Mode → (L.sum Language.order).Formula (Fin k)
  /-- The formula defining the accepting tuples, per mode. -/
  tgt : Mode → (L.sum Language.order).Formula (Fin k)

attribute [instance] TCSpec.modeFinite

namespace TCSpec

section Semantics

variable {L : Language.{0, 0}} (spec : TCSpec L) {A : Type} [L.Structure A] [LinearOrder A]

end Semantics

end TCSpec

end Lax485149.TransitiveClosure
end

-- Lax485149.DeterministicTransitiveClosure
section
namespace Lax485149.DeterministicTransitiveClosure
end Lax485149.DeterministicTransitiveClosure

namespace Lax485149.DeterministicTransitiveClosure.TCSpec
end Lax485149.DeterministicTransitiveClosure.TCSpec
end

-- Lax904597.Relativized
section
namespace Lax904597.Relativized
end Lax904597.Relativized

namespace Lax904597.Relativized.RelFOInterpretation
end Lax904597.Relativized.RelFOInterpretation

namespace Lax904597.Relativized.RelOrderedFOReduction
end Lax904597.Relativized.RelOrderedFOReduction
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

variable {L : Language.{0, 0}}

end Lax904597.SecondOrder
end

-- Lax904597.Classes
section
namespace Lax904597.Classes
end Lax904597.Classes

namespace Lax904597.Classes.ComplexityClass
end Lax904597.Classes.ComplexityClass
end

-- Lax485149.ClassL
section
namespace Lax485149.ClassL
end Lax485149.ClassL
end

-- Lax485149.SecondOrderAtoms
section
namespace Lax485149
end Lax485149

namespace Lax485149.SecondOrderAtoms
end Lax485149.SecondOrderAtoms

namespace Lax485149.SecondOrderAtoms.SOAtom
end Lax485149.SecondOrderAtoms.SOAtom
end

-- Lax485149.KromFragment
section
namespace Lax485149.KromFragment
end Lax485149.KromFragment

namespace Lax485149.KromFragment.KromClause
end Lax485149.KromFragment.KromClause

namespace Lax485149.KromFragment.KromLit
end Lax485149.KromFragment.KromLit

namespace Lax485149.KromFragment.KromProgram
end Lax485149.KromFragment.KromProgram
end

-- Lax485149.ClassNL
section
namespace Lax485149.ClassNL
end Lax485149.ClassNL
end

-- Lax485149.Problems
section
namespace Lax485149
end Lax485149

namespace Lax485149.Problems
end Lax485149.Problems

namespace Lax485149.Problems.DecisionProblem
end Lax485149.Problems.DecisionProblem

namespace Lax485149.Problems.DecisionProblem.ofPred
end Lax485149.Problems.DecisionProblem.ofPred
end

-- Lax535992.CircuitValue
section
namespace Lax535992
end Lax535992

namespace Lax535992.CircuitValue
end Lax535992.CircuitValue

namespace Lax535992.CircuitValue.GateVal
end Lax535992.CircuitValue.GateVal

namespace Lax535992.CircuitValue.circuitRel
end Lax535992.CircuitValue.circuitRel

namespace Lax535992.CircuitValue.circuitRel.isAnd
end Lax535992.CircuitValue.circuitRel.isAnd

namespace Lax535992.CircuitValue.circuitRel.isFalse
end Lax535992.CircuitValue.circuitRel.isFalse

namespace Lax535992.CircuitValue.circuitRel.isNot
end Lax535992.CircuitValue.circuitRel.isNot

namespace Lax535992.CircuitValue.circuitRel.isOr
end Lax535992.CircuitValue.circuitRel.isOr

namespace Lax535992.CircuitValue.circuitRel.isTrue
end Lax535992.CircuitValue.circuitRel.isTrue

namespace Lax535992.CircuitValue.circuitRel.left
end Lax535992.CircuitValue.circuitRel.left

namespace Lax535992.CircuitValue.circuitRel.out
end Lax535992.CircuitValue.circuitRel.out

namespace Lax535992.CircuitValue.circuitRel.right
end Lax535992.CircuitValue.circuitRel.right
end

-- Lax535992.HornFragment
section
namespace Lax535992
end Lax535992

namespace Lax535992.HornFragment
end Lax535992.HornFragment

namespace Lax535992.HornFragment.HornClause
end Lax535992.HornFragment.HornClause

namespace Lax535992.HornFragment.HornProgram
end Lax535992.HornFragment.HornProgram
end

-- Lax535992.ClassPTIME
section
namespace Lax535992.ClassPTIME
end Lax535992.ClassPTIME
end

-- Lax904597.Machines
section
namespace Lax904597.Machines
end Lax904597.Machines

namespace Lax904597.Machines.Config
end Lax904597.Machines.Config

namespace Lax904597.Machines.TMData
end Lax904597.Machines.TMData

namespace Lax904597.Machines.turingRel
end Lax904597.Machines.turingRel

namespace Lax904597.Machines.Config.ext
end Lax904597.Machines.Config.ext

namespace Lax904597.Machines.TMData.StepsIn
end Lax904597.Machines.TMData.StepsIn

namespace Lax904597.Machines.turingRel.acc
end Lax904597.Machines.turingRel.acc

namespace Lax904597.Machines.turingRel.blank
end Lax904597.Machines.turingRel.blank

namespace Lax904597.Machines.turingRel.inp
end Lax904597.Machines.turingRel.inp

namespace Lax904597.Machines.turingRel.le
end Lax904597.Machines.turingRel.le

namespace Lax904597.Machines.turingRel.posn
end Lax904597.Machines.turingRel.posn

namespace Lax904597.Machines.turingRel.right
end Lax904597.Machines.turingRel.right

namespace Lax904597.Machines.turingRel.start
end Lax904597.Machines.turingRel.start

namespace Lax904597.Machines.turingRel.tdst
end Lax904597.Machines.turingRel.tdst

namespace Lax904597.Machines.turingRel.tr
end Lax904597.Machines.turingRel.tr

namespace Lax904597.Machines.turingRel.tread
end Lax904597.Machines.turingRel.tread

namespace Lax904597.Machines.turingRel.tsrc
end Lax904597.Machines.turingRel.tsrc

namespace Lax904597.Machines.turingRel.twrite
end Lax904597.Machines.turingRel.twrite
end

-- Lax535992.DeterministicMachines
section
namespace Lax535992
end Lax535992

namespace Lax535992.DeterministicMachines
end Lax535992.DeterministicMachines

namespace Lax535992.DeterministicMachines.TMData
end Lax535992.DeterministicMachines.TMData
end

-- Lax535992.Game
section
namespace Lax535992
end Lax535992

namespace Lax535992.Game
end Lax535992.Game

namespace Lax535992.Game.WinsOn
end Lax535992.Game.WinsOn

namespace Lax535992.Game.andOrGraphRel
end Lax535992.Game.andOrGraphRel

namespace Lax535992.Game.andOrGraphRel.move
end Lax535992.Game.andOrGraphRel.move

namespace Lax535992.Game.andOrGraphRel.start
end Lax535992.Game.andOrGraphRel.start

namespace Lax535992.Game.andOrGraphRel.univ
end Lax535992.Game.andOrGraphRel.univ

namespace Lax535992.Game.andOrGraphRel.won
end Lax535992.Game.andOrGraphRel.won
end

-- Lax904597.Sat
section
namespace Lax904597.Sat

open FirstOrder FirstOrder.Language FirstOrder.Language.Structure Lax904597.Problems

/-- The relation symbols of CNF instances. -/
inductive satRel : ℕ → Type where
  /-- `isClause c`: the element `c` is a clause. -/
  | isClause : satRel 1
  /-- `posIn c x`: the variable `x` occurs positively in the clause `c`. -/
  | posIn : satRel 2
  /-- `negIn c x`: the variable `x` occurs negatively in the clause `c`. -/
  | negIn : satRel 2
  deriving DecidableEq

/-- The relational language of CNF instances: a unary predicate singling out
clauses, and two binary predicates for positive and negative occurrences of a
variable in a clause. -/
def sat : Language :=
  ⟨fun _ => Empty, satRel⟩

instance instIsRelationalSat : IsRelational sat := fun _ => (inferInstance : IsEmpty Empty)

/-- `isClause c`: the element `c` is a clause. -/
abbrev satIsClause : sat.Relations 1 := .isClause

/-- `posIn c x`: the variable `x` occurs positively in the clause `c`. -/
abbrev satPosIn : sat.Relations 2 := .posIn

/-- `negIn c x`: the variable `x` occurs negatively in the clause `c`. -/
abbrev satNegIn : sat.Relations 2 := .negIn

/-- A CNF instance is satisfiable if some assignment of truth values to its
elements makes every clause contain a true literal. -/
def Satisfiable (A : Type) [sat.Structure A] : Prop :=
  ∃ ν : A → Prop, ∀ c : A, RelMap satIsClause ![c] →
    ∃ x : A, (RelMap satPosIn ![c, x] ∧ ν x) ∨ (RelMap satNegIn ![c, x] ∧ ¬ν x)

/-- SAT: is the CNF instance satisfiable? Invariance transports the
assignment along the isomorphism, atom by atom. -/
def SAT : DecisionProblem sat where
  Holds := fun A inst => @Satisfiable A inst
  iso_invariant := fun {A B} _ _ e => by
    have rel₁ : ∀ {A B : Type} [sat.Structure A] [sat.Structure B] (e : A ≃[sat] B)
        (r : sat.Relations 1) (a : A), RelMap r ![a] ↔ RelMap r ![e a] := by
      intro A B _ _ e r a
      have h := StrongHomClass.map_rel e r ![a]
      have hv : e ∘ ![a] = ![e a] := funext fun i => Fin.cases rfl (fun j => j.elim0) i
      rw [hv] at h
      exact h.symm
    have rel₂ : ∀ {A B : Type} [sat.Structure A] [sat.Structure B] (e : A ≃[sat] B)
        (r : sat.Relations 2) (a b : A), RelMap r ![a, b] ↔ RelMap r ![e a, e b] := by
      intro A B _ _ e r a b
      have h := StrongHomClass.map_rel e r ![a, b]
      have hv : e ∘ ![a, b] = ![e a, e b] :=
        funext fun i => Fin.cases rfl (fun j => Fin.cases rfl (fun j => j.elim0) j) i
      rw [hv] at h
      exact h.symm
    have fwd : ∀ {A B : Type} [sat.Structure A] [sat.Structure B] (e : A ≃[sat] B),
        Satisfiable A → Satisfiable B := by
      intro A B _ _ e hA
      obtain ⟨ν, hν⟩ := hA
      refine ⟨fun b => ν (e.symm b), fun c hc => ?_⟩
      obtain ⟨x, hx⟩ := hν (e.symm c) ((rel₁ e.symm satIsClause c).mp hc)
      refine ⟨e x, ?_⟩
      exact hx.elim
        (fun hp => Or.inl ⟨by simpa using (rel₂ e satPosIn (e.symm c) x).mp hp.1,
          by simpa using hp.2⟩)
        (fun hn => Or.inr ⟨by simpa using (rel₂ e satNegIn (e.symm c) x).mp hn.1,
          by simpa using hn.2⟩)
    exact ⟨fwd e, fwd e.symm⟩

end Lax904597.Sat
end

-- Lax535992.HornSat
section
namespace Lax535992
end Lax535992

namespace Lax535992.HornSat
end Lax535992.HornSat
end

-- Lax535992.InflationaryFixedPoint
section
namespace Lax535992
end Lax535992

namespace Lax535992.InflationaryFixedPoint
end Lax535992.InflationaryFixedPoint

namespace Lax535992.InflationaryFixedPoint.SOBlock
end Lax535992.InflationaryFixedPoint.SOBlock

namespace Lax535992.InflationaryFixedPoint.StepDef
end Lax535992.InflationaryFixedPoint.StepDef
end

-- Lax535992.LeastFixedPoint
section
namespace Lax535992.LeastFixedPoint
end Lax535992.LeastFixedPoint

namespace Lax535992.LeastFixedPoint.Derives
end Lax535992.LeastFixedPoint.Derives

namespace Lax535992.LeastFixedPoint.LFPDef
end Lax535992.LeastFixedPoint.LFPDef
end

-- Lax535992.HornSatPTIMEComplete
section
namespace Lax535992.HornSatPTIMEComplete
end Lax535992.HornSatPTIMEComplete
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

end Lax751879.OrderedStructures
end

-- Lax751879.FixedPointSyntax
section
namespace Lax751879.FixedPointSyntax
end Lax751879.FixedPointSyntax

namespace Lax751879.FixedPointSyntax.RawFormula
end Lax751879.FixedPointSyntax.RawFormula

namespace Lax751879.FixedPointSyntax.RawFormula.Admissible
end Lax751879.FixedPointSyntax.RawFormula.Admissible

namespace Lax751879.FixedPointSyntax.RawFormula.conj
end Lax751879.FixedPointSyntax.RawFormula.conj

namespace Lax751879.FixedPointSyntax.RawFormula.equal
end Lax751879.FixedPointSyntax.RawFormula.equal

namespace Lax751879.FixedPointSyntax.RawFormula.exists'
end Lax751879.FixedPointSyntax.RawFormula.exists'

namespace Lax751879.FixedPointSyntax.RawFormula.less
end Lax751879.FixedPointSyntax.RawFormula.less

namespace Lax751879.FixedPointSyntax.RawFormula.lfp
end Lax751879.FixedPointSyntax.RawFormula.lfp

namespace Lax751879.FixedPointSyntax.RawFormula.neg
end Lax751879.FixedPointSyntax.RawFormula.neg

namespace Lax751879.FixedPointSyntax.RawFormula.positiveAt
end Lax751879.FixedPointSyntax.RawFormula.positiveAt

namespace Lax751879.FixedPointSyntax.RawFormula.relation
end Lax751879.FixedPointSyntax.RawFormula.relation

namespace Lax751879.FixedPointSyntax.RawFormula.truth
end Lax751879.FixedPointSyntax.RawFormula.truth

namespace Lax751879.FixedPointSyntax.RawFormula.variable
end Lax751879.FixedPointSyntax.RawFormula.variable
end

-- Lax751879.LeastFixedPoints
section
namespace Lax751879
end Lax751879

namespace Lax751879.LeastFixedPoints
end Lax751879.LeastFixedPoints

namespace Lax751879.LeastFixedPoints.stage
end Lax751879.LeastFixedPoints.stage
end

-- Lax751879.FixedPointSemantics
section
namespace Lax751879.FixedPointSemantics
end Lax751879.FixedPointSemantics

namespace Lax751879.FixedPointSemantics.eval
end Lax751879.FixedPointSemantics.eval
end

-- Lax751879.StructureEncoding
section
namespace Lax751879.StructureEncoding

open Lax751879.OrderedStructures

/-- All tuples, with the first coordinate varying slowest. -/
def tuples (n : Nat) : (k : Nat) → List (Fin k → Fin n)
  | 0 => [Fin.elim0]
  | k + 1 => (List.finRange n).flatMap fun a =>
      (tuples n k).map (Fin.cons a)

def unary (n : Nat) : List Bool := List.replicate n true ++ [false]

def encode {σ : Vocabulary} {k : Nat} (A : PointedStructure σ k) : List Bool :=
  unary A.structureValue.size ++
    (List.finRange σ.length).flatMap (fun r =>
      (tuples A.structureValue.size (σ.get r)).map (A.structureValue.relation r)) ++
    (List.finRange k).flatMap (fun i => unary (A.tuple i).val)

end Lax751879.StructureEncoding
end

-- Lax751879.PolynomialTime
section
namespace Lax751879.PolynomialTime
end Lax751879.PolynomialTime
end

-- Lax751879.FixedPointEvaluation
section
namespace Lax751879.FixedPointEvaluation
end Lax751879.FixedPointEvaluation
end

-- Lax751879.ImmermanVardi
section
namespace Lax751879.ImmermanVardi
end Lax751879.ImmermanVardi
end

-- Lax988886.FiniteStructures
section
namespace Lax988886.FiniteStructures.Isomorphism
end Lax988886.FiniteStructures.Isomorphism

namespace Lax988886.FiniteStructures

abbrev Vocabulary := Lax751879.OrderedStructures.Vocabulary

abbrev Structure := Lax751879.OrderedStructures.OrderedStructure

abbrev Property (σ : Vocabulary) := Structure σ → Prop

def encode {σ : Vocabulary} (A : Structure σ) : List Bool :=
  Lax751879.StructureEncoding.encode ⟨A, Fin.elim0⟩

def language {σ : Vocabulary} (Q : Property σ) (w : List Bool) : Prop :=
  ∃ A : Structure σ, encode A = w ∧ Q A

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
end Lax832283.LogicalBridge
end

-- Lax904597.CookLevin
section
namespace Lax904597.CookLevin
end Lax904597.CookLevin
end

-- Lax988886.NondeterministicPolynomialTime
section
namespace Lax988886.NondeterministicPolynomialTime

open Lax988886.FiniteStructures

def encodePair (p : List Bool × List Bool) : List Bool :=
  p.1.flatMap (fun b => [true, b]) ++ false :: p.2

def LanguageInNP (L : List Bool → Prop) : Prop :=
  ∃ (V : List Bool × List Bool → Bool) (p : Polynomial Nat),
    Nonempty (Turing.TM2ComputableInPolyTime encodePair (fun b => [b]) V) ∧
    ∀ w, L w ↔ ∃ c : List Bool, c.length ≤ p.eval w.length ∧ V (w, c) = true

end Lax988886.NondeterministicPolynomialTime
end

-- Lax988886.Fagin
section
namespace Lax988886.Fagin
end Lax988886.Fagin
end

-- Lax832283.MachineBridge
section
namespace Lax832283.MachineBridge

open FirstOrder Lax904597.Problems Lax904597.Classes Lax535992.ClassPTIME

open Lax832283.StringProblems Lax988886.FiniteStructures

open Lax988886.NondeterministicPolynomialTime Lax751879.PolynomialTime

/-- The encodings of satisfiable CNF instances form a language in NP. -/
axiom SAT_languageInNP (V : FinVocab Lax904597.Sat.sat) :
    LanguageInNP (Lax988886.FiniteStructures.language (toProperty V Lax904597.Sat.SAT))

end Lax832283.MachineBridge
end
