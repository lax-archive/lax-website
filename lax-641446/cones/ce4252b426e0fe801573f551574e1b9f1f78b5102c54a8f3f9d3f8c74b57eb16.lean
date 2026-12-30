-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Field
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.CharP.Two
import Mathlib.Algebra.Field.Subfield.Basic
import Mathlib.Algebra.Order.BigOperators.Expect
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Algebra.Polynomial.Roots
import Mathlib.Algebra.Polynomial.Splits
import Mathlib.Algebra.Polynomial.Taylor
import Mathlib.Analysis.Calculus.ContDiff.Convolution
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Log.NegMulLog
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Fin.VecNotation
import Mathlib.Data.Finset.Max
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.List.OfFn
import Mathlib.Data.Nat.Bitwise
import Mathlib.Data.Nat.Log
import Mathlib.Data.Rat.Floor
import Mathlib.Data.Real.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.FieldTheory.Finite.Basic
import Mathlib.FieldTheory.Finite.GaloisField
import Mathlib.FieldTheory.Finiteness
import Mathlib.FieldTheory.IsAlgClosed.AlgebraicClosure
import Mathlib.FieldTheory.IsAlgClosed.Basic
import Mathlib.FieldTheory.RatFunc.AsPolynomial
import Mathlib.FieldTheory.Separable
import Mathlib.GroupTheory.Index
import Mathlib.LinearAlgebra.Basis.Defs
import Mathlib.LinearAlgebra.Charpoly.BaseChange
import Mathlib.LinearAlgebra.Determinant
import Mathlib.LinearAlgebra.Dimension.Constructions
import Mathlib.LinearAlgebra.Dual.Lemmas
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.LinearAlgebra.FreeModule.Finite.Quotient
import Mathlib.LinearAlgebra.Lagrange
import Mathlib.LinearAlgebra.Matrix.Block
import Mathlib.LinearAlgebra.Matrix.Nondegenerate
import Mathlib.LinearAlgebra.Matrix.SchurComplement
import Mathlib.LinearAlgebra.Matrix.ToLinearEquiv
import Mathlib.LinearAlgebra.TensorProduct.Basis
import Mathlib.MeasureTheory.Constructions.Pi
import Mathlib.MeasureTheory.Function.Floor
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Integral.Bochner.SumMeasure
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.MeasureTheory.Integral.Pi
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.Probability.Moments.Variance
import Mathlib.Probability.ProbabilityMassFunction.Constructions
import Mathlib.Probability.ProbabilityMassFunction.Integrals
import Mathlib.RingTheory.AdjoinRoot
import Mathlib.RingTheory.AlgebraTower
import Mathlib.RingTheory.Algebraic.Basic
import Mathlib.RingTheory.Discriminant
import Mathlib.RingTheory.IntegralClosure.Algebra.Basic
import Mathlib.RingTheory.IntegralClosure.IntegrallyClosed
import Mathlib.RingTheory.LaurentSeries
import Mathlib.RingTheory.Norm.Basic
import Mathlib.RingTheory.Norm.Transitivity
import Mathlib.RingTheory.Polynomial.DegreeLT
import Mathlib.RingTheory.Polynomial.Eisenstein.Basic
import Mathlib.RingTheory.PowerSeries.Expand
import Mathlib.RingTheory.PowerSeries.Inverse
import Mathlib.RingTheory.PowerSeries.Substitution
import Mathlib.RingTheory.TensorProduct.Basic
import Mathlib.RingTheory.TensorProduct.Maps
import Mathlib.Tactic
import Mathlib.Tactic.DeriveFintype
import Mathlib.Tactic.Positivity

-- Lax641446.FiniteCuts
section
namespace Lax641446.FiniteCuts
end Lax641446.FiniteCuts
end

-- Lax641446.GapReduction
section
namespace Lax641446.GapReduction

open Lax641446.FiniteCuts

abbrev BitString := List Bool

/-- A self-delimiting binary block: unary length, terminator, then the bits. -/
def block (s : BitString) : BitString := List.replicate s.length true ++ false :: s

/-- Binary, not unary, representation of a natural number, with a length prefix. -/
def encodeNat (n : ℕ) : BitString := block (Computability.encodeNat n)

def encodePair (p : BitString × BitString) : BitString := block p.1 ++ p.2

/-- A finite-stack, finite-alphabet Turing machine with a polynomial step bound.

Mathlib's `FinTM2` only supplies alphabet finiteness for the input stack.  The
extra condition here requires *every* stack alphabet to be finite.  Thus one
cannot store an arbitrary natural number or a function in a single stack symbol.
-/
def Polytime {α β : Type} (ea : α → BitString) (eb : β → BitString)
    (f : α → β) : Prop :=
  ∃ M : Turing.TM2ComputableInPolyTime ea eb f, ∀ k, Finite (M.tm.Γ k)

structure Literal where
  index : ℕ
  positive : Bool
  deriving DecidableEq

structure Clause where
  first : Literal
  second : Literal
  third : Literal
  deriving DecidableEq

/-- Exactly three literals per clause; repetitions are permitted. -/
abbrev Formula := List Clause

def Literal.encode (l : Literal) : BitString := l.positive :: encodeNat l.index

def Clause.encode (c : Clause) : BitString :=
  c.first.encode ++ c.second.encode ++ c.third.encode

def encodeFormula (F : Formula) : BitString :=
  encodeNat F.length ++ F.flatMap Clause.encode

end Lax641446.GapReduction
end

-- Lax641446.ClauseGates
section
namespace Lax641446.ClauseGates

open Lax641446.GapReduction

open scoped Classical

noncomputable section

def literals (c : Clause) : Fin 3 → Literal := ![c.first,c.second,c.third]

def positions {A : Type} (address : ℕ → A) (c : Clause) : Fin 3 → A := fun i => address ((literals c i).index)

def pattern (c : Clause) : Fin 3 → Bool := fun i => !(literals c i).positive

def publicValue {K A : Type} [Field K] (F : Formula) (address : ℕ → A) (s : Fin 3 → A) (a : Fin 3 → Bool) : K :=
  if ∃ c∈F, positions address c=s ∧ pattern c=a then 1 else 0

def matchValue {K : Type} [Field K] (z : K) (wanted : Bool) : K := if wanted then z else 1-z

end

end Lax641446.ClauseGates
end

-- Lax641446.FiniteWeights
section
namespace Lax641446.FiniteWeights

variable {ι : Type*} [Fintype ι]

def total (w : ι → ℝ) : ℝ := ∑ i, w i

end Lax641446.FiniteWeights
end

-- Lax641446.RationalTables
section
namespace Lax641446.RationalTables

open Lax641446.FiniteWeights

structure Experiment (keys : ℕ) where
  seeds : ℕ
  patterns : ℕ
  slots : ℕ
  seed : Fin seeds → ℚ
  seed_nonneg : ∀ s, 0 ≤ seed s
  seed_total : ∑ s, seed s = 1
  pattern : Fin seeds → Fin patterns
  key : Fin seeds → Fin slots → Fin keys
  entry : Fin patterns → Fin slots → ℝ
  entry_nonneg : ∀ t j, 0 ≤ entry t j

def push {A : Type} [Semiring A] {s m k : ℕ} (π : Fin s → A)
    (x : Fin s → Fin m → A) (key : Fin s → Fin m → Fin k) (i : Fin k) : A :=
  ∑ t, π t * ∑ j, if key t j = i then x t j else 0

noncomputable section

variable {keys : ℕ}

def Experiment.law (X : Experiment keys) : Fin keys → ℝ :=
  push (fun s => (X.seed s : ℝ)) (fun s => X.entry (X.pattern s)) X.key

end

end Lax641446.RationalTables
end

-- Lax641446.NumericalExperiments
section
namespace Lax641446.NumericalExperiments

open MeasureTheory Lax641446.RationalTables

noncomputable section

structure Template (keys : ℕ) where
  seeds : ℕ
  patterns : ℕ
  slots : ℕ
  dimension : ℕ
  seed : Fin seeds → ℚ
  nonnegative : ∀ s, 0 ≤ seed s
  normalized : ∑ s, seed s = 1
  pattern : Fin seeds → Fin patterns
  law : Fin patterns → Measure (Fin dimension → ℝ)
  finite : ∀ t, IsFiniteMeasure (law t)
  outcome : Fin patterns → (Fin dimension → ℝ) → Fin slots
  measurable : ∀ t, Measurable (outcome t)
  key : Fin seeds → Fin slots → Fin keys

namespace Template

variable {k : ℕ} (X : Template k)

def experiment : Experiment k where
  seeds := X.seeds
  patterns := X.patterns
  slots := X.slots
  seed := X.seed
  seed_nonneg := X.nonnegative
  seed_total := X.normalized
  pattern := X.pattern
  key := X.key
  entry t j := (X.law t).real ((X.outcome t) ⁻¹' {j})
  entry_nonneg _ _ := ENNReal.toReal_nonneg

def result (s : Fin X.seeds) (x : Fin X.dimension → ℝ) := X.key s (X.outcome (X.pattern s) x)

def average (f : Fin X.seeds → (Fin X.dimension → ℝ) → ℝ) :=
  ∑ s, (X.seed s : ℝ) * ∫ x, f s x ∂(X.law (X.pattern s))

end Template

end

end Lax641446.NumericalExperiments
end

-- Lax641446.ScoreKeys
section
namespace Lax641446.ScoreKeys

open MeasureTheory

noncomputable section

open scoped Classical

abbrev Cube (b : ℕ) := Fin b → Bool

abbrev Names (b k : ℕ) := Fin k → Option (Fin b)

abbrev Description (b k g : ℕ) := Names b k × (Cube k → Fin g)

def restrictBits {b k : ℕ} (names : Names b k) (x : Cube b) : Cube k :=
  fun i => ((names i).map x).getD false

def evaluate {b k g : ℕ} (d : Description b k g) (x : Cube b) : Fin g :=
  d.2 (restrictBits d.1 x)

abbrev Key (b k g : ℕ) := ↥(Set.range (evaluate (b:=b) (k:=k) (g:=g)))

def normalize {b k g : ℕ} (d : Fin g) (f : Cube b → Fin g) : Key b k g :=
  if h : f ∈ Set.range evaluate then ⟨f,h⟩ else
    ⟨fun _ => d,⟨(fun _ => none,fun _ => d),rfl⟩⟩

def roundKey {b k g : ℕ} (d : Fin g) (grid : ℝ → Fin g) (score : Cube b → ℝ) : Key b k g :=
  normalize d (fun x => grid (score x))

def gridIndex (A m : ℕ) (x : ℝ) : Fin (2*A*m+1) :=
  ⟨min ⌊(x+A)*m + 1/2⌋₊ (2*A*m),(min_le_right _ _).trans_lt (Nat.lt_succ_self _)⟩

/-- Number the semantic keys once for the entire formula. -/
structure Coding (bits keys : ℕ) where
  arity : ℕ
  radius : ℕ
  mesh : ℕ
  positive : 0 < mesh
  number : Key bits arity (2*radius*mesh+1) ≃ Fin keys

namespace Coding

variable {b k : ℕ} (C : Coding b k)

def round (s : Cube b → ℝ) : Fin k := C.number (roundKey 0 (gridIndex C.radius C.mesh) s)

def error : ℝ := 1/(2*(C.mesh : ℝ))

def Local (s : Cube b → ℝ) : Prop :=
  (∃ (names : Names b C.arity) (f : Cube C.arity → ℝ), s = fun w => f (restrictBits names w)) ∧
  ∀ w, |s w| ≤ C.radius

end Coding

end

end Lax641446.ScoreKeys
end

-- Lax641446.KeyGraphs
section
namespace Lax641446.KeyGraphs
end Lax641446.KeyGraphs
end

-- Lax641446.ScoreTables
section
namespace Lax641446.ScoreTables
end Lax641446.ScoreTables
end

-- Lax641446.RoundedScores
section
namespace Lax641446.RoundedScores

open MeasureTheory Lax641446.NumericalExperiments Lax641446.FiniteWeights Lax641446.KeyGraphs

open Lax641446.ScoreTables

noncomputable section

open scoped Classical

abbrev Assignment (bits : ℕ) := Fin bits → Bool

abbrev Score (bits : ℕ) := Assignment bits → ℝ

structure Source where
  bits : ℕ
  keys : ℕ
  two : 2 ≤ keys
  demand : Template keys
  comparison : Template (keys*keys)
  norm : total demand.experiment.law = 1
  seedScale : ℕ
  positive : 0 < seedScale
  seeds : ∀ s, 0 < demand.seed s → 1/(seedScale : ℚ) ≤ demand.seed s
  coding : Lax641446.ScoreKeys.Coding bits keys
  demandScore : Fin demand.seeds → (Fin demand.dimension → ℝ) → Score bits
  first : Fin comparison.seeds → (Fin comparison.dimension → ℝ) → Score bits
  second : Fin comparison.seeds → (Fin comparison.dimension → ℝ) → Score bits
  demand_measurable : ∀ s, Measurable (demandScore s)
  first_measurable : ∀ s, Measurable (first s)
  second_measurable : ∀ s, Measurable (second s)
  demand_key : ∀ s, ∀ᵐ x ∂(demand.law (demand.pattern s)), coding.round (demandScore s x) = demand.result s x
  pair_key : ∀ s, ∀ᵐ x ∂(comparison.law (comparison.pattern s)),
    finProdFinEquiv (coding.round (first s x),coding.round (second s x)) = comparison.result s x
  fine : coding.error < 1/16
  budget : 2*coding.error*comparison.average (fun _ _ => 1) ≤ 1
  demand_local : ∀ s, ∀ᵐ x ∂(demand.law (demand.pattern s)), coding.Local (demandScore s x)
  comparison_local : ∀ s, ∀ᵐ x ∂(comparison.law (comparison.pattern s)),
    coding.Local (first s x) ∧ coding.Local (second s x)
  integrable_cost : ∀ w s, Integrable (fun x => |first s x w - second s x w|) (comparison.law (comparison.pattern s))

namespace Source

variable (X : Source)

end Source

end

end Lax641446.RoundedScores
end

-- Lax641446.ExteriorSelection
section
namespace Lax641446.ExteriorSelection

open Lax641446.RoundedScores Lax641446.FiniteWeights MeasureTheory

open scoped Classical

noncomputable section

abbrev Predicate (b : ℕ) := Assignment b → Bool

structure Law (α : Type) [Fintype α] where
  weight : α → ℝ
  nonnegative : ∀ a, 0 ≤ weight a
  total : ∑ a, weight a = 1

structure Primitive (b : ℕ) where
  types : ℕ
  mix : Law (Fin types)
  positive : ∀ i, 0 < mix.weight i
  law : Fin types → Law (Predicate b)
  target : Fin types → ℝ
  range : ∀ i, 0 ≤ target i ∧ target i ≤ 1
  orders : ℕ
  left : Fin orders → Fin types
  right : Fin orders → Fin types
  pair : Fin orders → Law (Predicate b × Predicate b)
  fst_law : ∀ j r, ∑ r', (pair j).weight (r,r') = (law (left j)).weight r
  snd_law : ∀ j r', ∑ r, (pair j).weight (r,r') = (law (right j)).weight r'
  inclusion : ∀ j r r', 0 < (pair j).weight (r,r') → ∀ x, r x = true → r' x = true

namespace Primitive

variable {b : ℕ} (S : Primitive b)

def honest : ℝ := ∑ i, S.mix.weight i*S.target i

end Primitive

/-- A list of primitive laws and its fixed repetition parameters. The conjunction
length is one plus the number of unchanged coordinates in a lifted comparison. -/
structure Tests (b : ℕ) where
  system : Primitive b
  context : ℕ
  lower : ℝ
  upper : ℝ
  bound : ℝ
  error : ℝ
  tolerance : ℝ
  lower_pos : 0 < lower
  upper_nonneg : 0 ≤ upper
  error_pos : 0 < error
  honest_pos : 0 < system.honest

namespace Tests

variable {b : ℕ} (M : Tests b)

end Tests

end

end Lax641446.ExteriorSelection
end

-- Lax641446.EntropyRounding
section
namespace Lax641446.EntropyRounding
end Lax641446.EntropyRounding
end

-- Lax641446.PrefixLaws
section
namespace Lax641446.PrefixLaws

open Lax641446.ExteriorSelection Lax641446.EntropyRounding Lax641446.FiniteWeights

open scoped Classical

noncomputable section

def mapLaw {α β : Type} [Fintype α] [Fintype β] (P : Law α) (f : α → β) : Law β where
  weight b := ∑ a, if f a=b then P.weight a else 0
  nonnegative _ := Finset.sum_nonneg (fun a _ => by split <;> first | exact P.nonnegative a | exact le_rfl)
  total := by rw [Finset.sum_comm]; simpa using P.total

end

end Lax641446.PrefixLaws
end

-- Lax641446.TagDichotomy
section
namespace Lax641446.TagDichotomy
end Lax641446.TagDichotomy
end

-- Lax641446.FourCalibration
section
namespace Lax641446.FourCalibration

open Lax641446.ExteriorSelection Lax641446.TagDichotomy Lax641446.PrefixLaws Lax641446.EntropyRounding

open Lax641446.FiniteWeights

open scoped BigOperators Classical

noncomputable section

def uniform (α : Type) [Fintype α] (nonempty : Nonempty α) : Law α where
  weight _ := 1/(Fintype.card α : ℝ)
  nonnegative _ := by positivity
  total := by
    let := nonempty
    simp [div_eq_mul_inv,Fintype.card_ne_zero]

def joint {α β : Type} [Fintype α] [Fintype β] (P : Law α) (Q : Law β) : Law (α × β) where
  weight x := P.weight x.1*Q.weight x.2
  nonnegative x := mul_nonneg (P.nonnegative _) (Q.nonnegative _)
  total := by rw [Fintype.sum_prod_type]; simp only [← Finset.mul_sum,Law.total,mul_one]

end

end Lax641446.FourCalibration
end

-- Lax641446.MaskedParity
section
namespace Lax641446.MaskedParity

open Lax641446.ExteriorSelection Lax641446.TagDichotomy Lax641446.FourCalibration

open Lax641446.PrefixLaws Lax641446.EntropyRounding

open scoped Classical BigOperators

noncomputable section

abbrev Times (K : Type) := Fin 4 ↪ K

/-- The field, the matrix space, the direction distribution, and the numbering of bit positions. -/
structure Presentation (b : ℕ) where
  K : Type
  space : Type
  [field : Field K]
  [charTwo : CharP K 2]
  [finiteK : Fintype K]
  [group : AddCommGroup space]
  [finiteSpace : Fintype space]
  [module : Module K space]
  fourTimes : Nonempty (Times K)
  directions : Law space
  label : (space × Kˣ) ≃ Fin b

attribute [instance] Presentation.field Presentation.charTwo Presentation.finiteK
  Presentation.group Presentation.finiteSpace Presentation.module

namespace Presentation

variable {b : ℕ} (P : Presentation b)

end Presentation

end

end Lax641446.MaskedParity
end

-- Lax641446.MaskedWalk
section
namespace Lax641446.MaskedWalk
end Lax641446.MaskedWalk
end

-- Lax641446.CayleySpectrum
section
namespace Lax641446.CayleySpectrum
end Lax641446.CayleySpectrum
end

-- Lax641446.EvaluationPencil
section
namespace Lax641446.EvaluationPencil

open Lax641446.FiniteWeights

open scoped BigOperators Classical

noncomputable section

variable {K : Type} [Field K] {m : ℕ}

def squareSpace (L : Submodule K (Fin m → K)) := Submodule.span K {w | ∃ f∈L, ∃ g∈L, w=f*g}

/-- The norm polynomial counts vanishing branches above each base value with multiplicity. -/
def NormControl (L : Submodule K (Fin m → K)) (rate : ℝ) : Prop :=
  ∃ base : Fin m → K, ∀ g ∈ squareSpace L, g ≠ 0 → ∃ p : Polynomial K, p ≠ 0 ∧
    (p.natDegree:ℝ) ≤ rate*m ∧ ∀ a : K,
    ((Finset.univ.filter (fun j => g j = 0)).val.map base).count a ≤ p.rootMultiplicity a

end

end Lax641446.EvaluationPencil
end

-- Lax641446.RankWalk
section
namespace Lax641446.RankWalk

open Lax641446.CayleySpectrum Lax641446.MaskedWalk Lax641446.MaskedParity Lax641446.ExteriorSelection

open Lax641446.EntropyRounding Lax641446.FourCalibration Lax641446.PrefixLaws Lax641446.FiniteWeights

open scoped Classical BigOperators

noncomputable section

abbrev Vec (K : Type) (d : ℕ) := Fin d → K

abbrev Mat (K : Type) (d : ℕ) := Fin d → Fin d → K

def outer {K : Type} [Field K] {d : ℕ} (u : Vec K d) : Mat K d := fun i j => u i*u j

def span {K : Type} [Field K] {d m : ℕ} (u : Fin m → Vec K d) : Submodule K (Mat K d) :=
  Submodule.span K (Set.range (fun j => outer (u j)))

def atom {K : Type} [Field K] {d m : ℕ} (u : Fin m → Vec K d) (j : Fin m) : span u :=
  ⟨outer (u j),Submodule.subset_span ⟨j,rfl⟩⟩

abbrev Blocks {K : Type} [Field K] {d m : ℕ} (u : Fin m → Vec K d) (n : ℕ) := Fin n → Fin n → span u

def rankOne {K : Type} [Field K] {d m n : ℕ} (u : Fin m → Vec K d) (j : Fin m) (c e : Vec K n) : Blocks u n :=
  fun i k => (c i*e k) • atom u j

def sampledLaw {K A : Type} [Field K] [Fintype K] [AddCommGroup A] [Fintype A] [Module K A]
    {d m n : ℕ} (u : Fin m → Vec K d) (indices : Nonempty (Fin m)) (label : Blocks u n ≃ₗ[K] A) : Law A :=
  mapLaw (joint (uniform _ indices) (joint (uniform (Vec K n) inferInstance) (uniform (Vec K n) inferInstance)))
    (fun s => label (rankOne u s.1 s.2.2 s.2.1))

end

end Lax641446.RankWalk
end

-- Lax641446.MinorSlack
section
namespace Lax641446.MinorSlack

open Matrix

open scoped Classical BigOperators

noncomputable section

variable {I K : Type} [Field K]

abbrev Mat (I K : Type) := Matrix I I K

def principal [DecidableEq I] (s : Finset I) (A : Mat I K) : K := Matrix.det (fun (i j : s) => A i j)

def diagonal [DecidableEq I] (s : Finset I) : Mat I K := Matrix.diagonal (fun i => if i∈s then 1 else 0)

end

end Lax641446.MinorSlack
end

-- Lax641446.OraclePacking
section
namespace Lax641446.OraclePacking

open Lax641446.MinorSlack Matrix

open scoped BigOperators Classical

noncomputable section

variable {I J S K : Type} [Field K]

/-- Row and column lists with a common finite indexing type. -/
structure Factor (I : Type) where
  indices : Type
  [finiteIndex : Fintype indices]
  [decidableIndex : DecidableEq indices]
  row : indices → I
  col : indices → I

attribute [instance] Factor.finiteIndex Factor.decidableIndex

end

end Lax641446.OraclePacking
end

-- Lax641446.TagFields
section
namespace Lax641446.TagFields
end Lax641446.TagFields
end

-- Lax641446.ClauseInterpolation
section
namespace Lax641446.ClauseInterpolation

open Lax641446.MinorSlack Lax641446.ClauseGates Lax641446.GapReduction

open scoped Classical BigOperators

noncomputable section

variable {I K : Type} [Field K] [DecidableEq I] [Fintype I]

abbrev Triple (I : Type) := Fin 3 × I

abbrev Pattern := Fin 3 → Bool

inductive Equation where
  | boolean
  | first (a : Pattern)
  | second (a : Pattern)
  | exclusion (a : Pattern)
  deriving DecidableEq, Fintype

def coefficients (t : Finset I → K) : Finset I → K :=
  Classical.epsilon (fun c : Finset I → K => ∀ S, ∑ s, c s * principal s (diagonal S) = t S)

def extend (t : Finset I → K) (A : Mat I K) : K := ∑ s, coefficients t s * principal s A

def slots (S : Finset (Triple I)) (i : Fin 3) := Finset.univ.filter (fun j : I => (i,j)∈S)

def publicTable (F : Formula) (address : ℕ → Finset I) (a : Pattern) : Mat (Triple I) K → K :=
  extend (fun S => publicValue F address (slots S) a)

end

end Lax641446.ClauseInterpolation
end

-- Lax641446.FormulaAddresses
section
namespace Lax641446.FormulaAddresses

open Lax641446.GapReduction

def names (F : Formula) := F.flatMap (fun c => [c.first.index,c.second.index,c.third.index])

def width (F : Formula) := (3*F.length+1).log2+1

def address (F : Formula) (n : ℕ) : Finset (Fin (width F)) :=
  Finset.univ.filter (fun i => ((names F).idxOf n).testBit i.val)

end Lax641446.FormulaAddresses
end

-- Lax641446.OrdinaryDecoding
section
namespace Lax641446.OrdinaryDecoding

open Lax641446.RoundedScores Lax641446.ExteriorSelection Lax641446.FiniteWeights

open scoped Classical

noncomputable section

structure Test (b : ℕ) where
  seeds : ℕ
  law : Law (Fin seeds)
  arity : ℕ
  query : Fin seeds → Fin arity → Fin b
  passes : Fin seeds → (Fin arity → Bool) → Bool

namespace Test

variable {b : ℕ} (T : Test b)

end Test

end

end Lax641446.OrdinaryDecoding
end

-- Lax641446.QuadraticLines
section
namespace Lax641446.QuadraticLines
end Lax641446.QuadraticLines
end

-- Lax641446.CleanRelations
section
namespace Lax641446.CleanRelations
end Lax641446.CleanRelations
end

-- Lax641446.FieldQuestions
section
namespace Lax641446.FieldQuestions

open Lax641446.MaskedParity Lax641446.ExteriorSelection Lax641446.FourCalibration

open Lax641446.QuadraticLines Lax641446.OrdinaryDecoding Lax641446.EntropyRounding Lax641446.CleanRelations Lax641446.PrefixLaws

open scoped Classical BigOperators

noncomputable section

variable {b : ℕ} (P : Presentation b)

structure Questions where
  seeds : ℕ
  law : Law (Fin seeds)
  arity : ℕ
  query : Fin seeds → Fin arity → P.space
  check : Fin seeds → (Fin arity → P.K) → Prop

def word {K : Type} [Field K] (ℓ : K →+ ZMod 2) (z : K) (m : Kˣ) : Bool := decide (ℓ ((m:K)*z)≠0)

def decode {K : Type} [Field K] (ℓ : K →+ ZMod 2) (v : Kˣ → Bool) : K :=
  if h : ∃ z, word ℓ z = v then h.choose else 0

def binary (ℓ : P.K →+ ZMod 2) (T : Questions P) : Test b :=
  let ix := Fintype.equivFin (Fin T.arity × P.Kˣ)
  { seeds := T.seeds, law := T.law, arity := Fintype.card (Fin T.arity × P.Kˣ)
    query := fun e j => P.label (T.query e (ix.symm j).1,(ix.symm j).2)
    passes := fun e v =>
      let ans := fun i (m : P.Kˣ) => v (ix (i,m))
      decide ((∀ i, ∃ z, word ℓ z = ans i) ∧ T.check e (fun i => decode ℓ (ans i))) }

end

end Lax641446.FieldQuestions
end

-- Lax641446.PrimitiveFamily
section
namespace Lax641446.PrimitiveFamily
end Lax641446.PrimitiveFamily
end

-- Lax641446.CompiledInstances
section
namespace Lax641446.CompiledInstances
end Lax641446.CompiledInstances
end

-- Lax641446.ReplicatedMatrix
section
namespace Lax641446.ReplicatedMatrix
end Lax641446.ReplicatedMatrix
end

-- Lax641446.IntegerReplication
section
namespace Lax641446.IntegerReplication
end Lax641446.IntegerReplication
end

-- Lax641446.MatrixEncoding
section
namespace Lax641446.MatrixEncoding

open Lax641446.GapReduction

def unary (n : ℕ) : BitString := List.replicate n true

def indexCode (p : (BitString × ℕ) × ℕ) : BitString :=
  encodePair (encodePair (p.1.1,unary p.1.2),unary p.2)

end Lax641446.MatrixEncoding
end

-- Lax641446.TableWriters
section
namespace Lax641446.TableWriters

open Lax641446.GapReduction Lax641446.IntegerReplication Lax641446.ScoreTables Lax641446.MatrixEncoding

open Lax641446.CompiledInstances Lax641446.ReplicatedMatrix

def oneIndex (p : BitString × ℕ) := encodePair (p.1,unary p.2)

end Lax641446.TableWriters
end

-- Lax641446.FieldLoops
section
namespace Lax641446.FieldLoops

open Lax641446.GapReduction Lax641446.MatrixEncoding Lax641446.TableWriters

variable {K : Type} [Field K] [Fintype K] {q : ℕ}

def code (e : K ≃ Fin q) (v : K) := unary (e v).val

end Lax641446.FieldLoops
end

-- Lax641446.ClauseOracle
section
namespace Lax641446.ClauseOracle

open Lax641446.ClauseInterpolation Lax641446.TagFields Lax641446.OraclePacking

open Lax641446.MinorSlack Lax641446.GapReduction Lax641446.ClauseGates

open scoped BigOperators Classical

noncomputable section

inductive Name where
  | assignment
  | gate (right : Bool) (a : Pattern)
  | slack (e : Equation) (k : Fin 3)
  deriving DecidableEq, Fintype

end

end Lax641446.ClauseOracle
end

-- Lax641446.BlockLayout
section
namespace Lax641446.BlockLayout

open Lax641446.ClauseOracle Lax641446.ClauseInterpolation Lax641446.TagFields Lax641446.OraclePacking

open Lax641446.RankWalk

open scoped Classical BigOperators

noncomputable section

abbrev Groups := (Fin 3 ⊕ (Bool × Fin 3)) ⊕ Name

variable {K : Type} [Field K] {d m : ℕ} (u : Fin m → Vec K d)

abbrev G := Groups → Groups → span u

abbrev AddressBlocks := Fin 3 → Fin 3 → span u

def addr (i : Fin 3) : Groups := .inl (.inl i)

def addressData (A : G u) : AddressBlocks u := fun i j => A (addr i) (addr j)

def flatten (B : AddressBlocks u) : Lax641446.MinorSlack.Mat (Triple (Fin d)) K :=
  fun i j => (B i.1 j.1).val i.2 j.2

def put (r : Bool) (B : AddressBlocks u) : G u
  | .inl (.inr (a,i)),.inl (.inr (b,j)) => if r=a ∧ r=b then B i j else 0
  | _,_ => 0

def diagBlock (std : ∀ i, ∃ j, u j=Pi.single i 1) (v : Vec K d) : span u :=
  ∑ i, v i • atom u ((std i).choose)

def select (std : ∀ i, ∃ j, u j=Pi.single i 1) (k : Fin d) (s : Name) (p q : Groups) : span u :=
  if p=.inr s ∧ q=.inr s then diagBlock u std (Pi.single k 1) else 0

def offBlocks (std : ∀ i, ∃ j, u j=Pi.single i 1) (T : AddressBlocks u) (i j : Fin 3) : span u :=
  if i=j then T i j - diagBlock u std (fun k => (T i j).val k k) else T i j

def diagonalBlocks (std : ∀ i, ∃ j, u j=Pi.single i 1) (f : K → K) (T : AddressBlocks u) (i j : Fin 3) : span u :=
  if i=j then diagBlock u std (fun k => f ((T i i).val k k)) else 0

def shear (r : Bool) (f : AddressBlocks u → AddressBlocks u) : Equiv.Perm (G u) where
  toFun A := A+put u r (f (addressData u A))
  invFun A := A-put u r (f (addressData u A))
  left_inv A := by
    have h : addressData u (A+put u r (f (addressData u A))) = addressData u A := by
      funext i j; change A _ _ + 0 = _; exact add_zero _
    dsimp only; rw [h,add_sub_cancel_right]
  right_inv A := by
    have h : addressData u (A-put u r (f (addressData u A))) = addressData u A := by
      funext i j; change A _ _ - 0 = _; exact sub_zero _
    dsimp only; rw [h,sub_add_cancel]

end

end Lax641446.BlockLayout
end

-- Lax641446.MatrixVerifier
section
namespace Lax641446.MatrixVerifier

open Lax641446.ClauseOracle Lax641446.ClauseInterpolation Lax641446.TagFields Lax641446.OraclePacking

open Lax641446.RankWalk Lax641446.BlockLayout Lax641446.GapReduction Lax641446.ClauseGates

open scoped BigOperators Classical

noncomputable section

variable {K : Type} [Field K] {d m : ℕ} (u : Fin m → Vec K d)

variable (std : ∀ i, ∃ j, u j=Pi.single i 1) (k : Fin d)

def swapLabel (i : Fin 3) : Equiv.Perm Groups :=
  Equiv.sumCongr (Equiv.sumCongr (Equiv.swap 0 i) (Equiv.refl _)) (Equiv.refl _)

def permute (i : Fin 3) : Equiv.Perm (G u) where
  toFun A := fun x y => A (swapLabel i x) (swapLabel i y)
  invFun A := fun x y => A ((swapLabel i).symm x) ((swapLabel i).symm y)
  left_inv A := by funext x y; simp
  right_inv A := by funext x y; simp

def Required (s : Fin 3) (r : Bool) : Prop := r=false ∨ s=1

end

end Lax641446.MatrixVerifier
end

-- Lax641446.BankAffinity
section
namespace Lax641446.BankAffinity
end Lax641446.BankAffinity
end

-- Lax641446.QueryLists
section
namespace Lax641446.QueryLists

open Lax641446.MaskedParity Lax641446.FieldQuestions Lax641446.ExteriorSelection

open Lax641446.EntropyRounding Lax641446.PrefixLaws Lax641446.CleanRelations Lax641446.FourCalibration

open scoped Classical BigOperators

noncomputable section

variable {V K : Type}

structure Expr (V K : Type) where
  arity : ℕ
  location : Fin arity → Equiv.Perm V
  result : V → (Fin arity → K) → K

def literal (f : V → K) : Expr V K := ⟨0,Fin.elim0,fun x _ => f x⟩

def lookup (t : Equiv.Perm V) : Expr V K := ⟨1,fun _ => t,fun _ v => v 0⟩

def Expr.map (E : Expr V K) (f : K → K) : Expr V K :=
  ⟨E.arity,E.location,fun x v => f (E.result x v)⟩

def Expr.join (E F : Expr V K) (op : K → K → K) : Expr V K where
  arity := E.arity+F.arity
  location := Fin.addCases E.location F.location
  result x v := op (E.result x (fun i => v (Fin.castAdd F.arity i))) (F.result x (fun j => v (Fin.natAdd E.arity j)))

def Expr.atPerm (E : Expr V K) (t : Equiv.Perm V) : Expr V K :=
  ⟨E.arity,fun i => t.trans (E.location i),fun x => E.result (t x)⟩

def Expr.padded (E : Expr V K) {n : ℕ} (i : Fin n) : Equiv.Perm V :=
  if h : i.val<E.arity then E.location ⟨i.val,h⟩ else Equiv.refl _

variable {b : ℕ} (P : Presentation b) {S : Type} [Fintype S] [Fintype V] [Nonempty V]
  (label : V ≃ P.space) (law : Law S) (E : S → Expr V P.K) (n : ℕ) (bound : ∀ s, (E s).arity≤n)

def takeAnswer (n : ℕ) (a : Fin n → P.K) {m : ℕ} (i : Fin m) : P.K :=
  if h : i.val<n then a ⟨i.val,h⟩ else 0

def compile : Questions P :=
  let ix := Fintype.equivFin (S × V)
  { seeds := Fintype.card (S × V)
    law := mapLaw (joint law (Lax641446.FourCalibration.uniform V inferInstance)) ix
    arity := n
    query e i := let s := ix.symm e; label ((E s.1).padded i s.2)
    check e v := let s := ix.symm e; (E s.1).result s.2 (takeAnswer P n v) = 0 }

end

end Lax641446.QueryLists
end

-- Lax641446.MatrixQuestions
section
namespace Lax641446.MatrixQuestions

open Lax641446.QueryLists Lax641446.MatrixVerifier Lax641446.ClauseOracle Lax641446.ClauseInterpolation

open Lax641446.BlockLayout Lax641446.RankWalk Lax641446.GapReduction Lax641446.ClauseGates

open Lax641446.MaskedParity Lax641446.FieldQuestions

open scoped BigOperators Classical

noncomputable section

abbrev BankTest := {p : Fin 3 × Bool // Required p.1 p.2}

inductive Kind (K : Type) where
  | clause (e : Equation)
  | invariance
  | additive (e : Equation) (bank : BankTest)
  | homogeneous (e : Equation) (bank : BankTest) (a : K)
  deriving DecidableEq, Fintype

variable {K : Type} [Field K] {d m : ℕ} (u : Fin m → Vec K d)

variable (std : ∀ i, ∃ j, u j=Pi.single i 1) (k : Fin d)

instance [Fintype K] : Fintype (span u) := Fintype.ofFinite _

def Parameters : Kind K → Type
  | .clause _ => Unit
  | .invariance => {V : G u // V (addr 0) (addr 0)=0}
  | .additive _ _ => AddressBlocks u × AddressBlocks u
  | .homogeneous _ _ _ => AddressBlocks u

instance [Fintype K] (t : Kind K) : Fintype (Parameters u t) := by cases t <;> dsimp [Parameters] <;> exact Fintype.ofFinite _

instance (t : Kind K) : Nonempty (Parameters u t) := by
  cases t <;> dsimp [Parameters]
  · exact ⟨()⟩
  · exact ⟨⟨0,rfl⟩⟩
  · exact ⟨0⟩
  · exact ⟨0⟩

def changeBy (f : Expr (G u) K) (t : Equiv.Perm (G u)) := (f.atPerm t).join f (·-·)

def fieldExpr (s : Name) : Expr (G u) K := changeBy u (lookup (Equiv.refl _)) (Equiv.addRight (select u std k s))

def mainExpr (F : Formula) (address : ℕ → Finset (Fin d)) (e : Equation) : Expr (G u) K :=
  let x (i : Fin 3) := (fieldExpr u std k .assignment).atPerm (permute u i)
  let bit (a : Pattern) (i : Fin 3) := (x i).map (fun z => matchValue z (a i))
  let y (a : Pattern) := fieldExpr u std k (.gate false a)
  let z (a : Pattern) := fieldExpr u std k (.gate true a)
  match e with
  | .boolean => ((x 0).join (x 0) (·*·)).join (x 0) (·-·)
  | .first a =>
    let table := Lax641446.QueryLists.literal (fun A => publicTable F address a (flatten u (addressData u A)))
    (y a).join (table.join (bit a 0) (·*·)) (·-·)
  | .second a => (z a).join ((bit a 1).join (bit a 2) (·*·)) (·-·)
  | .exclusion a => (y a).join (z a) (·*·)

def slackExpr (e : Equation) : Expr (G u) K :=
  let l (s : Fin 3) := fieldExpr u std k (.slack e s)
  let v := shear u false (offBlocks u std)
  let w := shear u true (diagonalBlocks u std (fun z => z-1))
  let g := shear u false (diagonalBlocks u std (fun z => z^2-z))
  ((changeBy u (l 0) v).join (changeBy u (changeBy u (l 1) w) v) (·+·)).join (changeBy u (l 2) g) (·+·)

def scaleBlock (a : K) (v : AddressBlocks u) : AddressBlocks u := a • v

def expression (F : Formula) (address : ℕ → Finset (Fin d)) :
    (t : Kind K) → Parameters u t → Expr (G u) K
  | .clause e,_ => (mainExpr u std k F address e).join (slackExpr u std k e) (·-·)
  | .invariance,v => changeBy u (fieldExpr u std k .assignment) (Equiv.addRight v.val)
  | .additive e ⟨⟨s,r⟩,_⟩,(v,w) =>
    changeBy u (changeBy u (fieldExpr u std k (.slack e s)) (Equiv.addRight (put u r v))) (Equiv.addRight (put u r w))
  | .homogeneous e ⟨⟨s,r⟩,_⟩ a,v =>
    (changeBy u (fieldExpr u std k (.slack e s)) (Equiv.addRight (put u r (scaleBlock u a v)))).join
      ((changeBy u (fieldExpr u std k (.slack e s)) (Equiv.addRight (put u r v))).map (fun z => a*z)) (·-·)

variable {b : ℕ} (p : Presentation b) {d m : ℕ} (v : Fin m → Vec p.K d)
  (h : ∀ i, ∃ j, v j=Pi.single i 1) (i : Fin d) (e : G v ≃ p.space)
  (F : Formula) (address : ℕ → Finset (Fin d)) (t : Kind p.K)

def questions := Lax641446.QueryLists.compile p e (Lax641446.FourCalibration.uniform (Parameters v t) inferInstance)
  (expression v h i F address t) 22

end

end Lax641446.MatrixQuestions
end

-- Lax641446.BlockDirections
section
namespace Lax641446.BlockDirections
end Lax641446.BlockDirections
end

-- Lax641446.PencilPresentation
section
namespace Lax641446.PencilPresentation

open Lax641446.MatrixQuestions Lax641446.MatrixVerifier Lax641446.BlockLayout

open Lax641446.RankWalk Lax641446.MaskedParity Lax641446.BlockDirections Lax641446.BankAffinity

open Lax641446.CleanRelations Lax641446.QuadraticLines

open scoped BigOperators Classical

noncomputable section

structure Pencil (K : Type) [Field K] [Fintype K] (d : ℕ) (μ : ℝ) where
  m : ℕ
  nonempty : Nonempty (Fin m)
  u : Fin m → Vec K d
  rate : ℝ
  evaluation : Submodule K (Fin m → K)
  rows : ∀ i, (fun j => u j i)∈evaluation
  standard : ∀ i, ∃ j, u j=Pi.single i 1
  norm : Lax641446.EvaluationPencil.NormControl evaluation rate
  spatial : rate+1/(Fintype.card K:ℝ)≤μ
  mask : 2/((Fintype.card Kˣ:ℝ)-2)≤μ

variable {K : Type} [Field K] [Fintype K] [CharP K 2] {d : ℕ} {μ : ℝ}

variable (C : Pencil K d μ)

def number := Fintype.equivFin Groups

def layout : Blocks C.u (Fintype.card Groups) ≃ₗ[K] G C.u where
  toFun A := fun i j => A (number i) (number j)
  invFun A := fun i j => A (number.symm i) (number.symm j)
  left_inv A := by funext i j; simp
  right_inv A := by funext i j; simp
  map_add' _ _ := rfl
  map_smul' _ _ := rfl

def bits := Fintype.card (G C.u × Kˣ)

abbrev position (times : Nonempty (Times K)) : Presentation (bits C) where
  K := K
  space := G C.u
  fourTimes := times
  directions := sampledLaw C.u C.nonempty (layout C)
  label := Fintype.equivFin _

end

end Lax641446.PencilPresentation
end

-- Lax641446.FormulaTests
section
namespace Lax641446.FormulaTests
end Lax641446.FormulaTests
end

-- Lax641446.NumberedTests
section
namespace Lax641446.NumberedTests

open Lax641446.FormulaTests Lax641446.PencilPresentation Lax641446.PrimitiveFamily

open Lax641446.MaskedParity Lax641446.QuadraticLines Lax641446.FormulaAddresses

open Lax641446.GapReduction Lax641446.MatrixQuestions Lax641446.BlockLayout

open scoped Classical

noncomputable section

variable {K : Type} [Field K] [Fintype K] [CharP K 2] {μ : ℝ}

variable (F : Formula) (C : Pencil K (width F) μ) (times : Nonempty (Times K))
    (label : G C.u × Kˣ ≃ Fin (bits C))

abbrev positions : Presentation (bits C) := {position C times with label := label}

end

end Lax641446.NumberedTests
end

-- Lax641446.ImageNumbering
section
namespace Lax641446.ImageNumbering
end Lax641446.ImageNumbering
end

-- Lax641446.SpanWriters
section
namespace Lax641446.SpanWriters

open Lax641446.RankWalk Lax641446.GapReduction Lax641446.MatrixEncoding Lax641446.FieldLoops

open Lax641446.ImageNumbering

noncomputable section

abbrev Table (K : Type) := BitString → ℕ → ℕ → K

variable {K : Type} [Field K] {q : ℕ}

def Reads (e : Fin q ≃ K) (p : Table K) :=
  Polytime indexCode (code e.symm) (fun a => p a.1.1 a.1.2 a.2)

end

end Lax641446.SpanWriters
end

-- Lax641446.MatrixTape
section
namespace Lax641446.MatrixTape
end Lax641446.MatrixTape
end

-- Lax641446.MatrixIteration
section
namespace Lax641446.MatrixIteration

open Lax641446.SpanWriters Lax641446.GapReduction Lax641446.MatrixEncoding

abbrev Grid (K : Type) := ℕ → ℕ → K

def agree {K : Type} (n m : ℕ) (A B : Grid K) := ∀ i < n, ∀ j < m, A i j=B i j

end Lax641446.MatrixIteration
end

-- Lax641446.ArrayWriters
section
namespace Lax641446.ArrayWriters

open Lax641446.GapReduction Lax641446.MatrixEncoding Lax641446.MatrixIteration

open Lax641446.MatrixTape Lax641446.SpanWriters

variable {α K : Type} [Fintype K] {q : ℕ}

def Cells (e : Fin q ≃ K) (c : α → BitString) (n m : α → ℕ) (A : α → Grid K) :=
  ∃ B : Table K, Reads e B ∧ ∀ x, agree (n x) (m x) (B (c x)) (A x)

end Lax641446.ArrayWriters
end

-- Lax641446.TowerIntegral
section
namespace Lax641446.TowerIntegral

noncomputable section

variable {K : Type} [Field K]

abbrev incl (K : Type) [Field K] := algebraMap (PowerSeries K) (LaurentSeries K)

def parameterMap (z : PowerSeries K) (hz : z.constantCoeff=0) : PowerSeries K →+* PowerSeries K :=
  (PowerSeries.substAlgHom (R:=K) (PowerSeries.HasSubst.of_constantCoeff_zero hz)).toRingHom

end

end Lax641446.TowerIntegral
end

-- Lax641446.TowerInfinity
section
namespace Lax641446.TowerInfinity

open Polynomial Lax641446.TowerIntegral

noncomputable section

variable {K F : Type} [Field K] [Field F]

def rhs (r : ℕ) (x : F) := ((x⁻¹)^r + x⁻¹)⁻¹

end

end Lax641446.TowerInfinity
end

-- Lax641446.TowerField
section
namespace Lax641446.TowerField

open Lax641446.TowerInfinity Lax641446.TowerIntegral

open scoped BigOperators Classical

noncomputable section

structure Level (K : Type) [Field K] (r n : ℕ) where
  F : Type
  [field : Field F]
  [base : Algebra (RatFunc K) F]
  x : Fin (n+1) → F
  initial : x (Fin.last n) = algebraMap (RatFunc K) F RatFunc.X⁻¹
  equations : ∀ i : Fin n, (x i.castSucc)^r + x i.castSucc = rhs r (x i.succ)
  basis : Module.Basis (Fin n → Fin r) (RatFunc K) F
  monomials : ∀ u, basis u = ∏ i : Fin n, (x i.castSucc)^(u i:ℕ)
  trace_one : ∀ [CharP K 2] (s : ℕ), 0<s → r=2^s → Algebra.discr (RatFunc K) basis=1
  embed : F →+* LaurentSeries K
  pole : embed (x 0) = (incl K PowerSeries.X)⁻¹

attribute [instance] Level.field Level.base

end

end Lax641446.TowerField
end

-- Lax641446.TowerCompanion
section
namespace Lax641446.TowerCompanion

open Lax641446.TowerField Lax641446.TowerInfinity

inductive Term where
  | zero | one | first | reciprocal
  | add (a b : Term) | neg (a : Term) | mul (a b : Term)
  deriving Repr

namespace Term

end Term

abbrev Index (r n : ℕ) := Fin n → Fin r

abbrev Entries (r n : ℕ) := Index r n → Index r n → Term

def same {r n : ℕ} (i j : Index r n) : Bool := finFunctionFinEquiv i == finFunctionFinEquiv j

def scalar {r n : ℕ} (c : Term) : Entries r n := fun i j => if same i j then c else .zero

def plus {r n : ℕ} (A B : Entries r n) : Entries r n := fun i j => .add (A i j) (B i j)

def product {r n : ℕ} (A B : Entries r n) : Entries r n := fun i j =>
  (List.ofFn fun k : Fin (r^n) =>
    let l := finFunctionFinEquiv.symm k
    Term.mul (A i l) (B l j)).foldr Term.add Term.zero

def power {r n : ℕ} (A : Entries r n) : ℕ → Entries r n
  | 0 => scalar .one
  | e+1 => product (power A e) A

def lift {r n : ℕ} (A : Entries r n) : Entries r (n+1) := fun i j =>
  if i 0=j 0 then A (Fin.tail i) (Fin.tail j) else .zero

def companion {r n : ℕ} (B : Entries r n) : Entries r (n+1) := fun i j =>
  if (j 0).val+1<r then
    if (i 0).val=(j 0).val+1 ∧ same (Fin.tail i) (Fin.tail j) then .one else .zero
  else
    .add (if (i 0).val=0 then B (Fin.tail i) (Fin.tail j) else .zero)
      (.neg (if (i 0).val=1 ∧ same (Fin.tail i) (Fin.tail j) then .one else .zero))

structure Stage (r n : ℕ) where
  generator : Fin n → Entries r n
  next : Entries r n
  nextInv : Entries r n

def extend {r n : ℕ} (P : Stage r n) : Stage r (n+1) :=
  let Y := companion P.next
  let C := lift P.nextInv
  let Yinv := product (plus (power Y (r-1)) (scalar .one)) C
  { generator := Fin.cons Y (fun j => lift (P.generator j))
    next := product (power Y (r+1)) C
    nextInv := plus (power Yinv r) Yinv }

def build (r : ℕ) : (n : ℕ) → Stage r n
  | 0 => ⟨Fin.elim0,scalar .first,scalar .reciprocal⟩
  | n+1 => extend (build r n)

end Lax641446.TowerCompanion
end

-- Lax641446.TowerRamifiedModel
section
namespace Lax641446.TowerRamifiedModel

open Lax641446.TowerIntegral

open scoped Classical

noncomputable section

structure Extension (K E : Type) [Field K] [Field E] (c : E ≃+* LaurentSeries K) (r : ℕ) (b : E) where
  T : Type
  [field : Field T]
  [base : Algebra E T]
  chart : T ≃+* LaurentSeries K
  generator : T
  equation : generator^r+generator=algebraMap E T b
  pole : chart generator=(incl K PowerSeries.X)⁻¹
  basis : Module.Basis (Fin r) E T
  powers : ∀ i, basis i=generator⁻¹^(i:ℕ)
  regular : ∀ t : T, chart t∈Set.range (incl K) ↔ ∀ i, c (basis.repr t i)∈Set.range (incl K)
  norm : ∀ t : T, t≠0 → (c (Algebra.norm E t)).order=(chart t).order
  disc : (c (Algebra.discr E basis)).order=(2*((r:ℤ)-1))
  substitution : ∃ (z : PowerSeries K) (hz : z.constantCoeff=0), z.order=r ∧
    ∀ f : PowerSeries K, chart (algebraMap E T (c.symm (incl K f)))=incl K (parameterMap z hz f)

attribute [instance] Extension.field Extension.base

end

end Lax641446.TowerRamifiedModel
end

-- Lax641446.TowerRamifiedRun
section
namespace Lax641446.TowerRamifiedRun

open Lax641446.TowerIntegral Lax641446.TowerInfinity

open scoped Classical BigOperators

noncomputable section

structure Run (K : Type) [Field K] (r n : ℕ) (x : LaurentSeries K) where
  E : Type
  [field : Field E]
  [base : Algebra (LaurentSeries K) E]
  chart : E ≃+* LaurentSeries K
  y : Fin (n+1) → E
  initial : y (Fin.last n)=algebraMap (LaurentSeries K) E x
  steps : ∀ i : Fin n, (y i.castSucc)^r+y i.castSucc=rhs r (y i.succ)
  next_pole : (chart (rhs r (y 0))).order= -1
  basis : Module.Basis (Fin n → Fin r) (LaurentSeries K) E
  monomials : ∀ u, basis u=∏ i : Fin n,(y i.castSucc)⁻¹^(u i:ℕ)
  regular : ∀ t : E, chart t∈Set.range (incl K) ↔ ∀ u, basis.repr t u∈Set.range (incl K)
  norm : ∀ t : E, t≠0 → (Algebra.norm (LaurentSeries K) t).order=(chart t).order
  discr_ne : Algebra.discr (LaurentSeries K) basis≠0
  disc : (Algebra.discr (LaurentSeries K) basis).order=2*((r:ℤ)^n-1)

attribute [instance] Run.field Run.base

end

end Lax641446.TowerRamifiedRun
end

-- Lax641446.TowerZeroBranches
section
namespace Lax641446.TowerZeroBranches
end Lax641446.TowerZeroBranches
end

-- Lax641446.TowerBranchData
section
namespace Lax641446.TowerBranchData

open Lax641446.TowerIntegral Lax641446.TowerInfinity Lax641446.TowerZeroBranches

open scoped Classical BigOperators

noncomputable section

structure Data (K : Type) [Field K] (r n : ℕ) (x : LaurentSeries K) where
  I : Type
  [finiteI : Fintype I]
  [orderI : LinearOrder I]
  J : I → Type
  [finiteJ : ∀ i, Fintype (J i)]
  [decJ : ∀ i, DecidableEq (J i)]
  E : I → Type
  [field : ∀ i, Field (E i)]
  [base : ∀ i, Algebra (LaurentSeries K) (E i)]
  chart : ∀ i, E i ≃+* LaurentSeries K
  y : ∀ i, Fin (n+1) → E i
  initial : ∀ i, y i (Fin.last n)=algebraMap (LaurentSeries K) (E i) x
  steps : ∀ i (a : Fin n), (y i a.castSucc)^r+y i a.castSucc=rhs r (y i a.succ)
  basis : ∀ i, Module.Basis (J i) (LaurentSeries K) (E i)
  monomials : ∀ i j, ∃ v : Fin n → ℕ, basis i j=∏ a : Fin n, (y i a.castSucc)⁻¹^(v a)
  separate : ∀ i j, i≠j → ∃ (l : Fin (n+1)) (a b : LaurentSeries K), a≠b ∧
    y i l=algebraMap (LaurentSeries K) (E i) a ∧ y j l=algebraMap (LaurentSeries K) (E j) b
  regular : ∀ i (t : E i), chart i t∈Set.range (incl K) ↔ ∀ j, (basis i).repr t j∈Set.range (incl K)
  norm : ∀ i (t : E i), t≠0 → (Algebra.norm (LaurentSeries K) t).order=(chart i t).order
  discr_ne : ∀ i, Algebra.discr (LaurentSeries K) (basis i)≠0
  disc : ∀ i, (Algebra.discr (LaurentSeries K) (basis i)).order=2*((Fintype.card (J i):ℤ)-1)
  degree : ∑ i, Fintype.card (J i)=r^n

attribute [instance] Data.finiteI Data.orderI Data.finiteJ Data.decJ Data.field Data.base

end

end Lax641446.TowerBranchData
end

-- Lax641446.TowerLocalBasis
section
namespace Lax641446.TowerLocalBasis
end Lax641446.TowerLocalBasis
end

-- Lax641446.TowerJets
section
namespace Lax641446.TowerJets
end Lax641446.TowerJets
end

-- Lax641446.TowerCoordinateBounds
section
namespace Lax641446.TowerCoordinateBounds
end Lax641446.TowerCoordinateBounds
end

-- Lax641446.TowerMonomialBounds
section
namespace Lax641446.TowerMonomialBounds

open Module Lax641446.TowerField Lax641446.TowerInfinity Lax641446.TowerIntegral Lax641446.TowerLocalBasis

open scoped BigOperators

variable {K : Type} [Field K]

def exponent (r n : ℕ) : ℕ := n*r*r^(n+1)

end Lax641446.TowerMonomialBounds
end

-- Lax641446.TowerPowerTest
section
namespace Lax641446.TowerPowerTest

open Module Lax641446.TowerField Lax641446.TowerLocalBasis

open Lax641446.TowerIntegral Lax641446.TowerCoordinateBounds Lax641446.TowerMonomialBounds

open scoped TensorProduct

open Polynomial

variable {K : Type} [Field K]

def powerIndex (q M : ℕ) := Nat.log q (M+1)+1

end Lax641446.TowerPowerTest
end

-- Lax641446.TowerCompanionPowers
section
namespace Lax641446.TowerCompanionPowers

open Lax641446.TowerCompanion Lax641446.TowerField Lax641446.TowerInfinity

def word {r n : ℕ} (u : Index r n) : Entries r n :=
  (List.ofFn (fun i : Fin n => power ((build r n).generator i) (u i).val)).foldr product (scalar .one)

def iteratePower {r n : ℕ} (q : ℕ) (A : Entries r n) : ℕ → Entries r n
  | 0 => A
  | k+1 => power (iteratePower q A k) q

def coefficient {r n : ℕ} (pos : 0<r) (q k : ℕ) (j u : Index r n) : Term :=
  iteratePower q (word u) k j (fun _ => ⟨0,pos⟩)

end Lax641446.TowerCompanionPowers
end

-- Lax641446.TowerPolynomialData
section
namespace Lax641446.TowerPolynomialData

open Polynomial Lax641446.TowerCompanion

abbrev Dense (F : Type) := List F

namespace Dense

variable {F : Type}

def add [Add F] : Dense F → Dense F → Dense F
  | [],b => b
  | a,[] => a
  | c::a,d::b => (c+d)::add a b

def neg [Neg F] (a : Dense F) : Dense F := a.map (-·)

def mul [Zero F] [Add F] [Mul F] : Dense F → Dense F → Dense F
  | [],_ => []
  | c::a,b => add (b.map (c*·)) (0::mul a b)

def pow [Zero F] [One F] [Add F] [Mul F] (a : Dense F) : ℕ → Dense F
  | 0 => [1]
  | n+1 => mul (pow a n) a

def coeff [Zero F] (p : Dense F) (n : ℕ) : F := p[n]?.getD 0

def first [Zero F] [DecidableEq F] (p : Dense F) : ℕ := p.findIdx (fun c => decide (c≠0))

end Dense

structure Fraction (F : Type) where
  num : Dense F
  den : Dense F
  deriving Repr

namespace Fraction

variable {F : Type} [Field F]

def natural (p : Dense F) : Fraction F := ⟨p,[1]⟩

def add (a b : Fraction F) : Fraction F :=
  ⟨Dense.add (Dense.mul a.num b.den) (Dense.mul b.num a.den),Dense.mul a.den b.den⟩

def neg (a : Fraction F) : Fraction F := ⟨Dense.neg a.num,a.den⟩

def mul (a b : Fraction F) : Fraction F := ⟨Dense.mul a.num b.num,Dense.mul a.den b.den⟩

def pow (a : Fraction F) (k : ℕ) : Fraction F := ⟨Dense.pow a.num k,Dense.pow a.den k⟩

def inv (a : Fraction F) : Fraction F := ⟨a.den,a.num⟩

def run (a b : Fraction F) : Term → Fraction F
  | .zero => natural []
  | .one => natural [1]
  | .first => a
  | .reciprocal => b
  | .add p q => add (run a b p) (run a b q)
  | .neg p => neg (run a b p)
  | .mul p q => mul (run a b p) (run a b q)

end Fraction

end Lax641446.TowerPolynomialData
end

-- Lax641446.RowElimination
section
namespace Lax641446.RowElimination

abbrev Row (F : Type) (m : ℕ) := Fin m → F

variable {F : Type} [Field F] {m n : ℕ}

def tabulate (x : Row F m) : Row F m :=
  let v := List.ofFn x
  fun i => v.get (i.cast List.length_ofFn.symm)

def dot (a x : Row F m) := ∑ i, x i * a i

def units (F : Type) [Field F] (m : ℕ) : List (Row F m) :=
  List.ofFn fun i => Pi.single i 1

variable [DecidableEq F]

def pivot (B : List (Row F m)) (f : Row F m → F) : Row F m :=
  match B.find? (fun v => decide (f v≠0)) with
  | none => 0
  | some p => (f p)⁻¹ • p

def eliminate (B : List (Row F m)) (f : Row F m → F) :=
  let p := pivot B f
  B.map fun v => tabulate (v - f v • p)

def solve (A : List (Row F m)) :=
  A.foldl (fun B a => eliminate B (dot a)) (units F m)

end Lax641446.RowElimination
end

-- Lax641446.RowNormalization
section
namespace Lax641446.RowNormalization

open Lax641446.RowElimination

variable {F : Type} [Field F] [DecidableEq F] {m : ℕ}

def first (B : List (Row F m)) :=
  (List.finRange m).find? fun j => B.any (fun x => decide (x j ≠ 0))

def extend {d : ℕ} (v : Row F m) (j : Fin m)
    (P : (Fin d → Row F m) × (Fin d → Fin m)) :
    (Fin (d+1) → Row F m) × (Fin (d+1) → Fin m) :=
  let u := tabulate (v - ∑ i, v (P.2 i) • P.1 i)
  (Fin.cons u P.1, Fin.cons j P.2)

def select (B : List (Row F m)) : (d : ℕ) → Option ((Fin d → Row F m) × (Fin d → Fin m))
  | 0 => some (Fin.elim0, Fin.elim0)
  | d+1 => (first B).bind fun j =>
      (select (eliminate B (· j)) d).map (extend (pivot B (· j)) j)

end Lax641446.RowNormalization
end

-- Lax641446.TowerAlgorithmBounds
section
namespace Lax641446.TowerAlgorithmBounds

def monomialShift (r n N : ℕ) := (n+2)*r*N^2

def window (r n N : ℕ) := (2*N-1)*monomialShift r n N+(r+1)

end Lax641446.TowerAlgorithmBounds
end

-- Lax641446.TowerGlobalSpace
section
namespace Lax641446.TowerGlobalSpace
end Lax641446.TowerGlobalSpace
end

-- Lax641446.TowerGroundSpace
section
namespace Lax641446.TowerGroundSpace
end Lax641446.TowerGroundSpace
end

-- Lax641446.TowerZeroCount
section
namespace Lax641446.TowerZeroCount
end Lax641446.TowerZeroCount
end

-- Lax641446.TowerNegativeRows
section
namespace Lax641446.TowerNegativeRows

open Lax641446.TowerIntegral Lax641446.TowerPolynomialData Polynomial

open scoped BigOperators

variable {F k : Type} [Field F] [Field k] {m : ℕ}

def product (ps : List (Dense F)) := ps.foldr Dense.mul [1]

def denominator (a : Fin m → Fraction F) := product (List.ofFn fun j => (a j).den)

def column (a : Fin m → Fraction F) (j : Fin m) :=
  Dense.mul (a j).num (product (List.ofFn fun i => if i=j then [1] else (a i).den))

def count [DecidableEq F] (a : Fin m → Fraction F) (h : ℕ) := Dense.first (denominator a)-h

def entry (a : Fin m → Fraction F) (i : ℕ) (j : Fin m) := Dense.coeff (column a j) i

end Lax641446.TowerNegativeRows
end

-- Lax641446.TowerPowerColumns
section
namespace Lax641446.TowerPowerColumns

open Lax641446.TowerCompanion Lax641446.TowerPolynomialData Lax641446.TowerField

open Lax641446.TowerNegativeRows Lax641446.TowerLocalBasis

variable {F K : Type} [Field F] [Field K] {r n : ℕ}

def variableAt : Option F → Fraction F
  | none => ⟨[1],[0,1]⟩
  | some a => ⟨[a,1],[1]⟩

def start (r : ℕ) (x : Fraction F) := ((x.inv.pow r).add x.inv).inv

def factor (r H e : ℕ) (x : Fraction F) :=
  (x.pow e).mul (((x.pow r).add x.neg).pow H).inv

def column (pos : 0<r) (q l H e : ℕ) (u : Option F) (j i : Index r n) : Fraction F :=
  let x := variableAt u
  let a := start r x
  ((factor r H e x).pow (q^l)).mul (Fraction.run a a.inv
    (Lax641446.TowerCompanionPowers.coefficient pos q l j i))

end Lax641446.TowerPowerColumns
end

-- Lax641446.TowerPackedColumns
section
namespace Lax641446.TowerPackedColumns

open Lax641446.TowerField Lax641446.TowerGroundSpace Lax641446.TowerGlobalSpace

open Lax641446.TowerCompanion Lax641446.TowerPowerColumns

variable {F K : Type} [Field F] [Field K] [Algebra F K] {r n w : ℕ}

def decode (r n w : ℕ) (a : Fin (r^n*w)) : Index r n × Fin w :=
  let p := finProdFinEquiv.symm a
  (finFunctionFinEquiv.symm p.1,p.2)

end Lax641446.TowerPackedColumns
end

-- Lax641446.TowerGroundMatrix
section
namespace Lax641446.TowerGroundMatrix

open Lax641446.TowerField Lax641446.TowerCompanion Lax641446.TowerPolynomialData

open Lax641446.TowerPackedColumns Lax641446.TowerPowerTest Lax641446.TowerGlobalSpace

open Lax641446.TowerMonomialBounds Lax641446.TowerNegativeRows

open Lax641446.TowerJets

variable {F K : Type} [Field F] [Field K] [Algebra F K] {r n w : ℕ}

def allowance (r n : ℕ) := (r^n-1)*exponent r n

def limit (r n : ℕ) := r^n*(allowance r n+exponent r n)

def steps (r n q : ℕ) := powerIndex q (limit r n)

def pole (r : ℕ) (u : Option F) := u.elim (r+1) (fun _ => 0)

def columns (pos : 0<r) (q H w : ℕ) (u : Option F) (j : Index r n)
    (a : Fin (r^n*w)) : Fraction F :=
  let z := decode r n w a
  Lax641446.TowerPowerColumns.column pos q (steps r n q) H z.2.val u j z.1

def width (r H : ℕ) := (r+1)*H+1

end Lax641446.TowerGroundMatrix
end

-- Lax641446.TowerMatrixValues
section
namespace Lax641446.TowerMatrixValues

open Lax641446.TowerField Lax641446.TowerZeroCount Lax641446.TowerPackedColumns

variable {F K : Type} [Field F] [Field K] [Algebra F K] {r n w : ℕ}

def entry (r n H w : ℕ) (v : Fin (n+1) → F) (a : Fin (r^n*w)) :=
  let z := decode r n w a
  let t := v (Fin.last n)
  (t^z.2.val / (t^r-t)^H) * ∏ i : Fin n, v i.castSucc ^ (z.1 i).val

def evaluate (r n H w : ℕ) (v : Fin (n+1) → F) (x : Fin (r^n*w) → F) :=
  ∑ a, x a * entry r n H w v a

end Lax641446.TowerMatrixValues
end

-- Lax641446.TowerTupleList
section
namespace Lax641446.TowerTupleList

open Lax641446.TowerZeroCount Lax641446.TowerField

variable {F K : Type} [Field F] [DecidableEq F] [Field K] [Algebra F K] {q : ℕ}

def addPoly (s : ℕ) (x : F) := x^(2^s)+x

def extend (field : List F) (s : ℕ) (xs : List F) :=
  let x := xs.headD 0
  (field.filter fun y => decide (addPoly s y=x^(2^s+1)/addPoly s x)).map (·::xs)

def enumerate (e : Fin q ≃ F) (s : ℕ) : ℕ → List (List F)
  | 0 => ((List.ofFn e).filter fun x => decide (addPoly s x ≠ 0)).map (fun a => [a])
  | n+1 => (enumerate e s n).flatMap (extend (List.ofFn e) s)

def tuple (e : Fin q ≃ F) (s n : ℕ) (j : Fin (enumerate e s n).length) : Fin (n+1) → F :=
  fun i => ((enumerate e s n).get j)[i.val]?.getD 0

variable [Fintype F] [CharP F 2]

end Lax641446.TowerTupleList
end

-- Lax641446.TowerMatrixCode
section
namespace Lax641446.TowerMatrixCode

open Lax641446.TowerTupleList Lax641446.TowerGroundMatrix Lax641446.TowerMatrixValues

open Lax641446.TowerAlgorithmBounds Lax641446.EvaluationPencil

variable {F : Type} [Field F] [DecidableEq F] {q : ℕ}

def bound (r n : ℕ) := window r n (r^n)

def dimension (r n : ℕ) := r^n*width r (bound r n)

def values (e : Fin q ≃ F) (s n : ℕ) (x : Fin (dimension (2^s) n) → F)
    (j : Fin (enumerate e s n).length) :=
  evaluate (2^s) n (bound (2^s) n) (width (2^s) (bound (2^s) n)) (tuple e s n j) x

end Lax641446.TowerMatrixCode
end

-- Lax641446.TowerEquationList
section
namespace Lax641446.TowerEquationList

open Lax641446.RowElimination Lax641446.TowerMatrixCode Lax641446.TowerGroundMatrix

open Lax641446.TowerNegativeRows Lax641446.TowerTupleList Lax641446.EvaluationPencil

variable {F : Type} [Field F] [DecidableEq F] {q r : ℕ}

def places (e : Fin q ≃ F) (r : ℕ) :=
  none :: (((List.ofFn e).filter (fun a => decide (a^r=a))).map some)

def rows (pos : 0<r) (n q H : ℕ) (u : Option F) (k : Fin (r^n)) :
    List (Row F (r^n*width r H)) :=
  let a := columns pos q H (width r H) u (finFunctionFinEquiv.symm k)
  let h := allowance r n + pole r u*q^(steps r n q)
  List.ofFn fun i : Fin (count a h) => tabulate (entry a i)

def equations (e : Fin q ≃ F) (pos : 0<r) (n H : ℕ) :=
  (places e r).flatMap fun u => (List.finRange (r^n)).flatMap (rows pos n q H u)

def generators (e : Fin q ≃ F) (s n : ℕ) :=
  let A := equations e (by positivity : 0<2^s) n (bound (2^s) n)
  (solve A).map fun v => tabulate (values e s n v)

end Lax641446.TowerEquationList
end

-- Lax641446.TowerComputedPencil
section
namespace Lax641446.TowerComputedPencil

open Lax641446.TowerTupleList Lax641446.TowerEquationList Lax641446.RowNormalization

open Lax641446.PencilPresentation

variable {F : Type} [Field F] [DecidableEq F] {q : ℕ}

def level (s d : ℕ) := Nat.clog (2^s) d

def sizeOfList (e : Fin q ≃ F) (s d : ℕ) := (enumerate e s (level s d)).length

def compute (e : Fin q ≃ F) (s d : ℕ) : Fin (sizeOfList e s d) → Fin d → F :=
  match select (generators e s (level s d)) d with
  | none => 0
  | some (R,_) => fun j i => R i j

end Lax641446.TowerComputedPencil
end

-- Lax641446.SpanIndex
section
namespace Lax641446.SpanIndex

open Lax641446.GapReduction Lax641446.MatrixEncoding Lax641446.ArrayWriters

open Lax641446.FormulaAddresses Lax641446.RankWalk Lax641446.TowerComputedPencil

noncomputable section

variable {K : Type} [Field K] [DecidableEq K] {q : ℕ}

abbrev Space (e : Fin q ≃ K) (s : ℕ) (F : Formula) := span (compute e s (width F))

def table {e : Fin q ≃ K} {s : ℕ} {F : Formula} (A : Space e s F) (i j : ℕ) :=
  if hi : i<width F then
    if hj : j<width F then A.val ⟨i,hi⟩ ⟨j,hj⟩ else 0
  else 0

end

end Lax641446.SpanIndex
end

-- Lax641446.FiniteIndex
section
namespace Lax641446.FiniteIndex

open Lax641446.GapReduction Lax641446.MatrixEncoding

noncomputable section

open scoped Classical

structure Code (X : Formula → Type) where
  count : Formula → ℕ
  time : Polytime encodeFormula unary count
  num : ∀ F, X F ≃ Fin (count F)

variable {X Y : Formula → Type} {α I : Type}

def Reads (A : Code X) (c : α → BitString) (F : α → Formula) (u : ∀ x, X (F x)) :=
  Polytime c unary (fun x => (A.num (F x) (u x)).val)

end

end Lax641446.FiniteIndex
end

-- Lax641446.BlockIndex
section
namespace Lax641446.BlockIndex

open Lax641446.GapReduction Lax641446.MatrixEncoding Lax641446.FiniteIndex

open Lax641446.FormulaAddresses Lax641446.TowerComputedPencil Lax641446.SpanIndex

open Lax641446.ArrayWriters Lax641446.BlockLayout

noncomputable section

variable {K : Type} [Field K] [DecidableEq K] {q : ℕ}

abbrev Mat (e : Fin q ≃ K) (s : ℕ) (F : Formula) := G (compute e s (width F))

def Entry {e : Fin q ≃ K} {s : ℕ} {α : Type} (c : α → BitString) (F : α → Formula)
    (A : ∀ x, Mat e s (F x)) :=
  ∀ i j, Cells e c (fun x => width (F x)) (fun x => width (F x))
    (fun x => table (A x i j))

structure Numbering (e : Fin q ≃ K) (s : ℕ) where
  base : Code (Mat e s)
  position : Code (fun F => Mat e s F × Kˣ)
  read : ∀ {α : Type} (c : α → BitString) (F : α → Formula),
    Polytime c encodeFormula F → ∀ A : ∀ x, Mat e s (F x), Reads base c F A ↔ Entry c F A
  mask : ∀ {α : Type} (c : α → BitString) (F : α → Formula),
    Polytime c encodeFormula F → ∀ (A : ∀ x, Mat e s (F x)) (m : Kˣ),
      Entry c F A → Reads position c F (fun x => (A x,m))

end

end Lax641446.BlockIndex
end

-- Lax641446.CellSmoothing
section
namespace Lax641446.CellSmoothing
end Lax641446.CellSmoothing
end

-- Lax641446.ScoreCells
section
namespace Lax641446.ScoreCells

open Lax641446.ScoreKeys Lax641446.CellSmoothing Lax641446.RoundedScores

open Lax641446.FiniteWeights Lax641446.ExteriorSelection MeasureTheory

noncomputable section

structure Program (b k : ℕ) where
  names : Names b k
  test : Cube k → Bool
  deriving Fintype

end

end Lax641446.ScoreCells
end

-- Lax641446.KeyWriters
section
namespace Lax641446.KeyWriters

open Lax641446.ScoreKeys Lax641446.MatrixEncoding Lax641446.GapReduction

noncomputable section

open scoped Classical

def name {b : ℕ} (x : Option (Fin b)) := ((finSuccEquiv b).symm x).val

end

end Lax641446.KeyWriters
end

-- Lax641446.SeedTables
section
namespace Lax641446.SeedTables
end Lax641446.SeedTables
end

-- Lax641446.DemandWriters
section
namespace Lax641446.DemandWriters

open Lax641446.ScoreKeys Lax641446.KeyWriters Lax641446.GapReduction Lax641446.ScoreCells

open Lax641446.MatrixEncoding Lax641446.TableWriters Lax641446.SeedTables

noncomputable section

open scoped Classical

structure Draws (k : ℕ) where
  bits : BitString → ℕ
  count : BitString → ℕ
  query : BitString → ℕ → Fin k → ℕ
  test : BitString → ℕ → ℕ
  bits_time : Polytime id unary bits
  count_time : Polytime id unary count
  query_time : ∀ i, Polytime oneIndex unary (fun p => query p.1 p.2 i)
  test_time : Polytime oneIndex unary (fun p => test p.1 p.2)

variable {k b d a R m : ℕ}

def code (t : Cube k → Bool) := (Fintype.equivFin _ t).val

structure Reads (D : Draws k) (x : BitString) (draw : Fin d → Program b k) : Prop where
  bits : D.bits x = b
  count : D.count x = d
  query : ∀ (s : Fin d) i, D.query x s i = name ((draw s).names i)
  test : ∀ s : Fin d, D.test x s = code (draw s).test

end

end Lax641446.DemandWriters
end

-- Lax641446.TargetWriters
section
namespace Lax641446.TargetWriters

open Lax641446.GapReduction Lax641446.ScoreKeys Lax641446.ScoreCells Lax641446.DemandWriters

open Lax641446.ExteriorSelection Lax641446.OrdinaryDecoding Lax641446.PrimitiveFamily

open Lax641446.PrefixLaws Lax641446.FourCalibration

noncomputable section

open scoped Classical

variable {k b d l : ℕ}

def raw (T : Test b) (s : Fin T.seeds) : Program b T.arity :=
  ⟨fun j => some (T.query s j),T.passes s⟩

def Sampled {k : ℕ} (D : Draws k) (x : BitString) (T : Test b) :=
  ∃ (ar : T.arity=k) (d : ℕ) (hd : 0<d) (e : Fin d → Fin T.seeds),
    mapLaw (uniform (Fin d) ⟨⟨0,hd⟩⟩) e=T.law ∧
    Reads D x (fun s => ar ▸ raw T (e s))

end

end Lax641446.TargetWriters
end

-- Lax641446.ComputedTests
section
namespace Lax641446.ComputedTests

open Lax641446.GapReduction Lax641446.MatrixEncoding Lax641446.FormulaAddresses

open Lax641446.TowerComputedPencil Lax641446.PencilPresentation Lax641446.MaskedParity

open Lax641446.NumberedTests Lax641446.BlockIndex Lax641446.BlockLayout

noncomputable section

open scoped Classical

variable {K : Type} [Field K] [Fintype K] {q s : ℕ} {e : Fin q ≃ K}
  {μ : ℝ}

structure Data (e : Fin q ≃ K) (s : ℕ) (μ : ℝ) where
  pos : 0<s
  size : q=(2^s)^2
  room : 2^s+1<q-2^s
  index : Numbering e s
  times : Nonempty (Times K)
  bit : K →+ ZMod 2
  nb : ∃ a, bit a≠0
  rate : ℝ
  spatial : rate+1/(Fintype.card K:ℝ)≤μ
  mask : 2/((Fintype.card Kˣ:ℝ)-2)≤μ
  nonempty : ∀ F, Nonempty (Fin (sizeOfList e s (width F)))
  evaluation : ∀ F, Submodule K (Fin (sizeOfList e s (width F)) → K)
  rows : ∀ F i, (fun j => compute e s (width F) j i) ∈ evaluation F
  standard : ∀ F i, ∃ j, compute e s (width F) j=Pi.single i 1
  norm : ∀ F, Lax641446.EvaluationPencil.NormControl (evaluation F) rate

variable (D : Data e s μ) (F : Formula)

def pencil : Pencil K (width F) μ :=
  ⟨_,D.nonempty F,compute e s (width F),D.rate,D.evaluation F,D.rows F,D.standard F,D.norm F,
    D.spatial,D.mask⟩

set_option maxHeartbeats 250000 in
def labels : G (pencil D F).u × Kˣ ≃ Fin (bits (pencil D F)) :=
  (D.index.position.num F).trans (finCongr
    (((Fintype.card_congr (D.index.position.num F)).trans (Fintype.card_fin _)).symm))

abbrev present [CharP K 2] := Lax641446.NumberedTests.positions F (pencil D F) D.times (labels D F)

end

end Lax641446.ComputedTests
end

-- Lax641446.ExpressionReaders
section
namespace Lax641446.ExpressionReaders
end Lax641446.ExpressionReaders
end

-- Lax641446.ExtraSampler
section
namespace Lax641446.ExtraSampler

open Lax641446.GapReduction Lax641446.TargetWriters Lax641446.DemandWriters

open Lax641446.ComputedTests Lax641446.FieldQuestions Lax641446.BlockIndex

open Lax641446.TowerComputedPencil Lax641446.FormulaAddresses

open Lax641446.ExpressionReaders Lax641446.MatrixQuestions

noncomputable section

open scoped Classical

variable {K : Type} [Field K] [Fintype K] [CharP K 2] {q s : ℕ} {e : Fin q ≃ K} {μ : ℝ}

abbrev test (D : Data e s μ) (t : Kind K) (F : Formula) :=
  binary (present D F) D.bit (questions (present D F) _ (D.standard F) ⟨0,Nat.succ_pos _⟩
    (Equiv.refl _) F (address F) t)

def slots (K : Type) [Field K] [Fintype K] := Fintype.card (Fin 22 × Kˣ)

axiom sampler (D : Data e s μ) (t : Kind K) :
    ∃ P : Draws (slots K), ∀ F, Sampled P (encodeFormula F) (test D t F)

end

end Lax641446.ExtraSampler
end
