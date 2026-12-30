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
import Mathlib.MeasureTheory.Integral.Bochner.ContinuousLinearMap
import Mathlib.MeasureTheory.Integral.Bochner.SumMeasure
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.MeasureTheory.Integral.Pi
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.Probability.Independence.Integration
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

-- Lax641446.FiniteWeights
section
namespace Lax641446.FiniteWeights

variable {ι : Type*} [Fintype ι]

def indicator (b : Bool) : ℝ := if b then 1 else 0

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

-- Lax641446.GapReduction
section
namespace Lax641446.GapReduction
end Lax641446.GapReduction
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

def mixture (r : Predicate b) : ℝ := ∑ i, S.mix.weight i*(S.law i).weight r

def honest : ℝ := ∑ i, S.mix.weight i*S.target i

end Primitive

def conjunction {t b : ℕ} (r : Fin t → Predicate b) : Predicate b :=
  fun x => decide (∀ i, r i x = true)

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

open Lax641446.ExteriorSelection Lax641446.FiniteWeights

noncomputable section

def mean {α : Type} [Fintype α] (P : Law α) (f : α → ℝ) := ∑ a, P.weight a * f a

end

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

def sampled {α : Type} [Fintype α] {n : ℕ} (L : Fin n → Law α) : Law (Fin n → α) where
  weight a := ∏ i, (L i).weight (a i)
  nonnegative a := Finset.prod_nonneg fun i _ => (L i).nonnegative (a i)
  total := by rw [← Fintype.prod_sum]; simp only [Law.total,Finset.prod_const_one]

def mixture {b : ℕ} (S : Primitive b) : Law (Predicate b) where
  weight := S.mixture
  nonnegative r := Finset.sum_nonneg fun i _ => mul_nonneg (S.mix.nonnegative i) ((S.law i).nonnegative r)
  total := by
    unfold Primitive.mixture
    rw [Finset.sum_comm]
    simp only [← Finset.mul_sum,Law.total,mul_one,S.mix.total]

def productLaw {b : ℕ} (P : Law (Predicate b)) (n : ℕ) :=
  mapLaw (sampled (fun _ : Fin n => P)) conjunction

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

-- Lax641446.WidthThreshold
section
namespace Lax641446.WidthThreshold

open Lax641446.ExteriorSelection Lax641446.FiniteWeights Lax641446.PrefixLaws

open Lax641446.EntropyRounding Lax641446.FourCalibration MeasureTheory

open scoped Classical BigOperators

noncomputable section

abbrev Vertical {b : ℕ} (M : Tests b) := Option (Fin (M.context+1) → Fin M.system.types)

abbrev Ordered {b : ℕ} (M : Tests b) := Fin M.system.orders × (Fin M.context → Fin M.system.types)

def vertical {b : ℕ} (M : Tests b) : Vertical M → Law (Predicate b)
  | none => productLaw (mixture M.system) (M.context+1)
  | some s => mapLaw (sampled (fun i => M.system.law (s i))) conjunction

def ordered {b : ℕ} (M : Tests b) (j : Ordered M) : Law (Predicate b × Predicate b) :=
  mapLaw (joint (M.system.pair j.1) (sampled (fun i => M.system.law (j.2 i))))
    (fun x => (conjunction (Fin.cons x.1.1 x.2),conjunction (Fin.cons x.1.2 x.2)))

end

end Lax641446.WidthThreshold
end

-- Lax641446.ScoreFreezing
section
namespace Lax641446.ScoreFreezing

open Lax641446.ExteriorSelection Lax641446.EntropyRounding

noncomputable section

abbrev Half (h : ℕ) := ↥((Finset.univ : Finset (Fin (2*h))).powersetCard h)

end

end Lax641446.ScoreFreezing
end

-- Lax641446.ScoreMarginals
section
namespace Lax641446.ScoreMarginals

open MeasureTheory

noncomputable section

variable {ι : Type} [Fintype ι] [DecidableEq ι] {X : ι → Type} [∀ i, MeasurableSpace (X i)]

variable (μ : (i : ι) → Measure (X i))

def splice (s : Finset ι) (x y : (i : ι) → X i) (i : ι) : X i := if i ∈ s then x i else y i

def reveal (s : Finset ι) (f : ((i : ι) → X i) → ℝ) (x : (i : ι) → X i) :=
  ∫ y, f (splice s x y) ∂Measure.pi μ

end

end Lax641446.ScoreMarginals
end

-- Lax641446.ScoreNoiseSpectrum
section
namespace Lax641446.ScoreNoiseSpectrum
end Lax641446.ScoreNoiseSpectrum
end

-- Lax641446.ScoreCapture
section
namespace Lax641446.ScoreCapture

open MeasureTheory Lax641446.ScoreFreezing Lax641446.ScoreMarginals Lax641446.ScoreNoiseSpectrum

open Lax641446.EntropyRounding

open scoped Classical

noncomputable section

variable {M : ℕ}

abbrev Slot (h : Fin M → ℕ) := (j : Fin M) × Fin (2*h j)

abbrev Coord (h : Fin M → ℕ) := Slot h × Bool

variable {h : Fin M → ℕ}

def frozen (u : (j : Fin M) → Half (h j)) : Finset (Slot h) :=
  Finset.univ.filter (fun i => i.2 ∈ (u i.1).val)

def present (F : Finset (Slot h)) (i : Slot h) : Finset (Coord h) :=
  insert (i,false) (Finset.univ.filter (fun c => c.1 ∈ F))

def both (F : Finset (Slot h)) (i : Slot h) := insert (i,true) (present F i)

def presentations (h : Fin M → ℕ) : Finset (Coord h) := Finset.univ.filter (fun c => c.2 = false)

variable {X : Coord h → Type} [∀ i, MeasurableSpace (X i)] (μ : (i : Coord h) → Measure (X i))

end

end Lax641446.ScoreCapture
end

-- Lax641446.DemandSlots
section
namespace Lax641446.DemandSlots

open Lax641446.RoundedScores MeasureTheory

noncomputable section

/-- Add one independent slot to the partial sum at $x$. -/
def step (p s : ℝ) (f : ℝ → ℝ) (x : ℝ) : ℝ :=
  (1-p/2)*f x + (p/4)*(∫ u in (-1:ℝ)..1, f (x+s*u))

structure Stage where
  size : ℕ
  scale : ℝ

/-- Squared scale bounds of Section 6, together with the bound on each summand. -/
def Admissible (p : ℝ) (stages : List Stage) : Prop :=
  0 ≤ p ∧ p ≤ 1 ∧ 0 < stages.length ∧ ∀ j ∈ stages,
    |j.scale| ≤ 1 ∧ 1 ≤ p*j.scale^2*stages.length*j.size ∧
    p*j.scale^2*stages.length*j.size ≤ 4

end

end Lax641446.DemandSlots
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

-- Lax641446.PrimitiveFamily
section
namespace Lax641446.PrimitiveFamily
end Lax641446.PrimitiveFamily
end

-- Lax641446.TruthSlots
section
namespace Lax641446.TruthSlots
end Lax641446.TruthSlots
end

-- Lax641446.PrimaryScoreLaw
section
namespace Lax641446.PrimaryScoreLaw

open Lax641446.ExteriorSelection Lax641446.RoundedScores Lax641446.FiniteWeights

open Lax641446.DemandSlots Lax641446.TruthSlots MeasureTheory Set

noncomputable section

def pmf {α : Type} [Fintype α] (P : Law α) : PMF α :=
  PMF.ofFintype (fun i => ENNReal.ofReal (P.weight i)) (by
    rw [← ENNReal.ofReal_sum_of_nonneg (fun i _ => P.nonnegative i), P.total, ENNReal.ofReal_one])

def amplitude : Measure ℝ :=
  ENNReal.ofReal (1/2) • Measure.dirac 0 +
  ENNReal.ofReal (1/4) • volume.restrict (Ioc (-1 : ℝ) 1)

end

end Lax641446.PrimaryScoreLaw
end

-- Lax641446.PrimaryScoreCoordinates
section
namespace Lax641446.PrimaryScoreCoordinates
end Lax641446.PrimaryScoreCoordinates
end

-- Lax641446.ScoreAmplitudeBounds
section
namespace Lax641446.ScoreAmplitudeBounds

open MeasureTheory Lax641446.ScoreFreezing Lax641446.ScoreMarginals Lax641446.ScoreCapture

open Lax641446.EntropyRounding Lax641446.PrimaryScoreCoordinates Lax641446.PrimaryScoreLaw

open Lax641446.ExteriorSelection Lax641446.RoundedScores Lax641446.FiniteWeights Lax641446.ScoreNoiseSpectrum

noncomputable section

variable {M : ℕ} {h : Fin M → ℕ}

def background (F : Finset (Slot h)) : Finset (Coord h) :=
  presentations h ∪ (Finset.univ.filter (fun c => c.1 ∈ F))

variable {X : Coord h → Type} [∀ c, MeasurableSpace (X c)] (μ : (c : Coord h) → Measure (X c))

def basic (F : Finset (Slot h)) (i : Slot h) (f : ((c : Coord h) → X c) → ℝ) (x : (c : Coord h) → X c) :=
  reveal μ (insert (i,true) (background F)) f x - reveal μ (background F) f x

end

end Lax641446.ScoreAmplitudeBounds
end

-- Lax641446.ScorePathMenu
section
namespace Lax641446.ScorePathMenu

open MeasureTheory Lax641446.ExteriorSelection Lax641446.RoundedScores Lax641446.FiniteWeights

open Lax641446.WidthThreshold Lax641446.PrefixLaws Lax641446.PrimaryScoreLaw

open scoped Classical

noncomputable section

variable {b : ℕ}

abbrev Mode (M : Tests b) := Vertical M ⊕ ((Ordered M × Bool) ⊕ Bool)

abbrev Tag (M : Tests b) (J : ℕ) := Mode M × (Fin J → Bool) × Bool

instance labelSpace (M : Tests b) (J : ℕ) : MeasurableSpace (Option (Tag M J)) := ⊤

abbrev Data (b : ℕ) := (Predicate b × Predicate b) × ℝ × ℝ

def draw (M : Tests b) : Mode M → Law (Predicate b × Predicate b)
  | .inl v => mapLaw (vertical M v) fun r => (r,r)
  | .inr (.inl (j,_)) => ordered M j
  | .inr (.inr _) => mapLaw (vertical M none) fun r => (r,r)

def time : Measure ℝ := volume.restrict (Set.Ioc (0:ℝ) 1)

def sign (d : Bool) : ℝ := if d then 1 else -1

def endpoints (M : Tests b) (m : Mode M) (σ : Bool) (x : Data b) (w : Assignment b) : ℝ × ℝ :=
  let s := sign σ
  let r₀ := indicator (x.1.1 w)
  let r₁ := indicator (x.1.2 w)
  match m with
  | .inl _ => (-s*r₀,s*r₀)
  | .inr (.inl (_,true)) => (s*r₀,s*r₁)
  | .inr (.inl (_,false)) => (-s*r₁,-s*r₀)
  | .inr (.inr true) => (-s*r₀,x.2.1*r₀)
  | .inr (.inr false) => (x.2.1*r₀,s*r₀)

def path (M : Tests b) (m : Mode M) (σ : Bool) (x : Data b) (w : Assignment b) :=
  let y := endpoints M m σ x w
  (1-x.2.2)*y.1 + x.2.2*y.2

def labels (M : Tests b) (J : ℕ) (α : ℝ) (h0 : 0 ≤ α) (h1 : α ≤ 1) : Law (Option (Tag M J)) where
  weight c := match c with
    | none => 1-α
    | some _ => α/Fintype.card (Tag M J)
  nonnegative c := by cases c <;> simp only <;> positivity
  total := by
    have : Nonempty (Tag M J) := ⟨.inr (.inr false),fun _ => false,false⟩
    have ne : (Fintype.card (Tag M J):ℝ) ≠ 0 := by exact_mod_cast Fintype.card_ne_zero
    rw [Fintype.sum_option]
    simp only [Finset.sum_const,Finset.card_univ,nsmul_eq_mul]
    field_simp
    ring

def update (M : Tests b) {J : ℕ} (cell : Assignment b → Fin J) (primary : Score b)
    (z : Option (Tag M J) × Data b) (w : Assignment b) : ℝ :=
  match z.1 with
  | none => primary w
  | some c => sign c.2.2 * path M c.1 (c.2.1 (cell w)) z.2 w

end

end Lax641446.ScorePathMenu
end

-- Lax641446.DeletedBackgrounds
section
namespace Lax641446.DeletedBackgrounds

open Lax641446.RoundedScores MeasureTheory

noncomputable section

variable {X Y D : Type} [MeasurableSpace X] [MeasurableSpace Y] [MeasurableSpace D] {b : ℕ}

def draws (n : ℕ) (ρ : Measure Y) := Measure.pi (fun _ : Fin n => ρ)

variable {E : Type} [MeasurableSpace E]

def translate (s a : ℝ) (r : Lax641446.ExteriorSelection.Predicate b) (B : Score b) : Score b :=
  fun w => B w+s*a*Lax641446.FiniteWeights.indicator (r w)

end

end Lax641446.DeletedBackgrounds
end

-- Lax641446.ScoreSmoothing
section
namespace Lax641446.ScoreSmoothing

open MeasureTheory Set

noncomputable section

def density (ξ x : ℝ) := 15/(16*ξ)*(max (1-x^2/ξ^2) 0)^2

end

end Lax641446.ScoreSmoothing
end

-- Lax641446.CellSmoothing
section
namespace Lax641446.CellSmoothing

open MeasureTheory Lax641446.ScoreSmoothing

noncomputable section

abbrev Vec (n : ℕ) := Fin n → ℝ

def axis (ξ : ℝ) : Measure ℝ := volume.withDensity (fun t => ENNReal.ofReal (density ξ t))

def law (n : ℕ) (ξ : ℝ) := Measure.pi (fun _ : Fin n => axis ξ)

def smoothed {n : ℕ} (ξ : ℝ) (F : Vec n → ℝ) (u : Vec n) := ∫ v, F (u+v) ∂law n ξ

def gradient {n : ℕ} (ξ : ℝ) (F : Vec n → ℝ) (u : Vec n) (i : Fin n) :=
  fderiv ℝ (smoothed ξ F) u (Pi.single i 1)

end

end Lax641446.CellSmoothing
end

-- Lax641446.ProjectedGradients
section
namespace Lax641446.ProjectedGradients
end Lax641446.ProjectedGradients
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

def Program.eval {b k : ℕ} (P : Program b k) (w : Assignment b) := P.test (restrictBits P.names w)

def blank (b k : ℕ) : Program b k := ⟨fun _ => none,fun _ => false⟩

structure Record (b k : ℕ) where
  primary : Program b k
  fresh : Option (Program b k × Program b k)

def entry {b k : ℕ} (x : Record b k) : Fin 3 → Program b k :=
  ![x.primary,x.fresh.elim (blank b k) Prod.fst,x.fresh.elim (blank b k) Prod.snd]

def number (k : ℕ) : Cube k ≃ Fin (2^k) :=
  (Fintype.equivFin _).trans (finCongr (by simp [Cube]))

def cell {b k : ℕ} (names : Names b k) (w : Assignment b) := number k (restrictBits names w)

def refine {b a k s : ℕ} (old : Names b a) (x : Fin s → Record b k) : Names b (a+s*(3*k)) :=
  Fin.addCases old fun j =>
    let io := finProdFinEquiv.symm j
    let tq := finProdFinEquiv.symm io.2
    (entry (x io.1) tq.1).names tq.2

end

end Lax641446.ScoreCells
end

-- Lax641446.PrimitivePrograms
section
namespace Lax641446.PrimitivePrograms

open Lax641446.ScoreKeys Lax641446.ScoreCells Lax641446.RoundedScores Lax641446.ExteriorSelection

open Lax641446.PrefixLaws Lax641446.PrimitiveFamily

open scoped Classical

noncomputable section

def pairEval {b k : ℕ} (x : Program b k × Program b k) := (x.1.eval,x.2.eval)

end

end Lax641446.PrimitivePrograms
end

-- Lax641446.ScoreReplacementCost
section
namespace Lax641446.ScoreReplacementCost

open MeasureTheory Lax641446.ExteriorSelection Lax641446.RoundedScores Lax641446.ScorePathMenu

open Lax641446.PrimaryScoreLaw Lax641446.FiniteWeights

noncomputable section

variable {b : ℕ}

abbrev State (M : Tests b) (J : ℕ) := (Predicate b × ℝ) × (Option (Tag M J) × Data b)

end

end Lax641446.ScoreReplacementCost
end

-- Lax641446.PresentedTrials
section
namespace Lax641446.PresentedTrials

open MeasureTheory Lax641446.ScoreCells Lax641446.PrimitivePrograms Lax641446.ExteriorSelection

open Lax641446.ScorePathMenu Lax641446.PrimaryScoreLaw Lax641446.PrefixLaws Lax641446.WidthThreshold

open Lax641446.RoundedScores Lax641446.ScoreKeys

noncomputable section

variable {b k : ℕ}

instance (b k : ℕ) : MeasurableSpace (Program b k) := ⊤

structure Sampler (M : Tests b) (k : ℕ) where
  primary : Law (Program b k)
  fresh : Mode M → Law (Program b k × Program b k)
  primary_law : mapLaw primary Program.eval = vertical M none
  fresh_law : ∀ m, mapLaw (fresh m) pairEval = draw M m

abbrev Fresh (b k : ℕ) := (Program b k × Program b k) × ℝ × ℝ

abbrev Sample (M : Tests b) (k J : ℕ) := (Program b k × ℝ) × Option (Tag M J) × Fresh b k

def chosen {M : Tests b} {J : ℕ} (tag : Option (Tag M J)) : Mode M :=
  tag.elim (.inr (.inr false)) Prod.fst

def freshLaw {M : Tests b} (P : Sampler M k) (m : Mode M) : Measure (Fresh b k) :=
  (pmf (P.fresh m)).toMeasure.prod (amplitude.prod time)

def trialLaw {M : Tests b} (P : Sampler M k) (J : ℕ) (α : ℝ) (h0 : 0 ≤ α) (h1 : α ≤ 1) :=
  ∑ c, ENNReal.ofReal ((labels M J α h0 h1).weight c) •
    (freshLaw P (chosen c)).map (fun x => (c,x))

def sampleLaw {M : Tests b} (P : Sampler M k) (J : ℕ) (α : ℝ) (h0 : 0 ≤ α) (h1 : α ≤ 1) :
    Measure (Sample M k J) := ((pmf P.primary).toMeasure.prod amplitude).prod (trialLaw P J α h0 h1)

def decode {M : Tests b} {J : ℕ} (x : Sample M k J) : Lax641446.ScoreReplacementCost.State M J :=
  ((x.1.1.eval,x.1.2),x.2.1,pairEval x.2.2.1,x.2.2.2)

def questions {M : Tests b} {J : ℕ} (x : Sample M k J) : Record b k :=
  ⟨x.1.1,x.2.1.map (fun _ => x.2.2.1)⟩

def trialScore {M : Tests b} {l : ℕ} (old : Names b l) (x : Sample M k (2^l)) : Score b :=
  let d := decode x
  update M (cell old) (fun w => d.1.2 * Lax641446.FiniteWeights.indicator (d.1.1 w)) d.2

end

end Lax641446.PresentedTrials
end

-- Lax641446.ScoreHistory
section
namespace Lax641446.ScoreHistory

open MeasureTheory Lax641446.ScoreKeys Lax641446.ScoreCells Lax641446.RoundedScores

open Lax641446.PrimitivePrograms Lax641446.PresentedTrials Lax641446.ExteriorSelection

open Lax641446.FiniteWeights

noncomputable section

variable {b k : ℕ}

structure Stage where
  count : ℕ
  scale : ℝ
  rate : ℝ
  lower : 0 ≤ rate
  upper : rate ≤ 1

def nextSize (k l : ℕ) (j : Stage) := l+j.count*(3*k)

abbrev Batch (M : Tests b) (k l : ℕ) (j : Stage) := Fin j.count → Sample M k (2^l)

def batchLaw {M : Tests b} (P : Sampler M k) (l : ℕ) (j : Stage) : Measure (Batch M k l j) :=
  Measure.pi (fun _ : Fin j.count => sampleLaw P (2^l) j.rate j.lower j.upper)

def nextNames {M : Tests b} {l : ℕ} (old : Names b l) {j : Stage} (x : Batch M k l j) : Names b (nextSize k l j) :=
  refine old (fun i => questions (x i))

def primary {M : Tests b} {l : ℕ} (j : Stage) (x : Batch M k l j) (w : Assignment b) :=
  j.scale*∑ i, (x i).1.2*indicator ((x i).1.1.eval w)

def actual {M : Tests b} {l : ℕ} (old : Names b l) (j : Stage) (x : Batch M k l j) (w : Assignment b) :=
  j.scale*∑ i, trialScore old (x i) w

def World (M : Tests b) (k : ℕ) : ℕ → List Stage → Type
  | _, [] => Unit
  | l, j::js => Batch M k l j × World M k (nextSize k l j) js

@[reducible] instance worldSpace (M : Tests b) (k : ℕ) : (l : ℕ) → (js : List Stage) → MeasurableSpace (World M k l js)
  | _, [] => inferInstanceAs (MeasurableSpace Unit)
  | l, j::js => @Prod.instMeasurableSpace (Batch M k l j) (World M k (nextSize k l j) js) inferInstance (worldSpace M k _ js)

def worldLaw {M : Tests b} (P : Sampler M k) : (l : ℕ) → (js : List Stage) → Measure (World M k l js)
  | _, [] => Measure.dirac ()
  | l, j::js => (batchLaw P l j).prod (worldLaw P (nextSize k l j) js)

def start {M : Tests b} : (l : ℕ) → (js : List Stage) → World M k l js → Score b
  | _, [], _ => 0
  | l, j::js, x => primary j x.1 + start (nextSize k l j) js x.2

def after {M : Tests b} : {l : ℕ} → (old : Names b l) → (js : List Stage) → ℕ → World M k l js → Score b
  | _, _, [], _, _ => 0
  | l, _, j::js, 0, x => start l (j::js) x
  | _, old, j::js, t+1, x => actual old j x.1 + after (nextNames old x.1) js t x.2

def endSize (k : ℕ) : ℕ → List Stage → ℕ
  | l, [] => l
  | l, j::js => endSize k (nextSize k l j) js

def ending {M : Tests b} : {l : ℕ} → Names b l → (js : List Stage) → World M k l js → Names b (endSize k l js)
  | _, old, [], _ => old
  | _, old, _::js, x => ending (nextNames old x.1) js x.2

end

end Lax641446.ScoreHistory
end

-- Lax641446.FrozenScoreExperiment
section
namespace Lax641446.FrozenScoreExperiment

open MeasureTheory Lax641446.ScoreKeys Lax641446.ScoreCells Lax641446.ScoreHistory

open Lax641446.RoundedScores Lax641446.ExteriorSelection Lax641446.PresentedTrials

noncomputable section

variable {b k : ℕ}

abbrev Sample (M : Tests b) (k l : ℕ) (js : List Stage) := World M k 0 js × World M k l js

def law {M : Tests b} (P : Sampler M k) (l : ℕ) (js : List Stage) : Measure (Sample M k l js) :=
  (worldLaw P 0 js).prod (worldLaw P l js)

def score {M : Tests b} {l : ℕ} (old : Names b l) (js : List Stage) (t : ℕ) (x : Sample M k l js) :=
  start 0 js x.1 + after old js t x.2

end

end Lax641446.FrozenScoreExperiment
end

-- Lax641446.HistoryNoise
section
namespace Lax641446.HistoryNoise

open MeasureTheory Lax641446.ScoreKeys Lax641446.ScoreCells Lax641446.ScoreHistory

open Lax641446.RoundedScores Lax641446.ExteriorSelection Lax641446.PresentedTrials Lax641446.CellSmoothing

noncomputable section

variable {b k : ℕ}

def Noise (k : ℕ) : ℕ → List Stage → Type
  | l, [] => Vec (2^l)
  | l, j::js => Vec (2^l) × Noise k (nextSize k l j) js

@[reducible] instance noiseSpace (k : ℕ) : (l : ℕ) → (js : List Stage) → MeasurableSpace (Noise k l js)
  | l, [] => inferInstanceAs (MeasurableSpace (Vec (2^l)))
  | l, j::js => @Prod.instMeasurableSpace (Vec (2^l)) (Noise k (nextSize k l j) js) inferInstance (noiseSpace k _ js)

def noiseLaw (k : ℕ) : (l : ℕ) → (js : List Stage) → (ℕ → ℝ) → Measure (Noise k l js)
  | l, [], ξ => law (2^l) (ξ 0)
  | l, j::js, ξ => (law (2^l) (ξ 0)).prod (noiseLaw k (nextSize k l j) js (fun i => ξ (i+1)))

def shift {M : Tests b} : {l : ℕ} → (old : Names b l) → (js : List Stage) → ℕ → World M k l js → Noise k l js → Score b
  | _, old, [], _, _, r, w => r (cell old w)
  | _, old, _::_, 0, _, r, w => r.1 (cell old w)
  | _, old, _::js, t+1, x, r, w => r.1 (cell old w) + shift (nextNames old x.1) js t x.2 r.2 w

end

end Lax641446.HistoryNoise
end

-- Lax641446.CoarseBackground
section
namespace Lax641446.CoarseBackground

open MeasureTheory Lax641446.ScoreHistory Lax641446.ScoreKeys Lax641446.ScoreCells Lax641446.HistoryNoise

open Lax641446.RoundedScores Lax641446.ExteriorSelection Lax641446.PresentedTrials

noncomputable section

open scoped Classical

variable {b k l : ℕ} {M : Tests b}

abbrev Outside (M : Tests b) (k l : ℕ) (pre : List Stage) (s : Stage) (post : List Stage) :=
  (World M k l pre × World M k (nextSize k (endSize k l pre) s) post) × Noise k l (pre++s::post)

def outsideLaw (P : Sampler M k) (l : ℕ) (pre : List Stage) (s : Stage) (post : List Stage) (ξ : ℕ → ℝ) :=
  ((worldLaw P l pre).prod (worldLaw P (nextSize k (endSize k l pre) s) post)).prod (noiseLaw k l (pre++s::post) ξ)

def prefixNoise (k l : ℕ) : (pre : List Stage) → (s : Stage) → (post : List Stage) →
    Noise k l (pre++s::post) → Noise k l pre
  | [], _, _, z => z.1
  | t::pre, s, post, z => (z.1,prefixNoise k (nextSize k l t) pre s post z.2)

def background (old : Names b l) (pre : List Stage) (s : Stage) (post : List Stage) (B : Score b)
    (z : Outside M k l pre s post) : Score b :=
  B+after old pre pre.length z.1.1+start (nextSize k (endSize k l pre) s) post z.1.2+
    shift old pre pre.length z.1.1 (prefixNoise k l pre s post z.2)

def contribution (old : Names b l) (pre : List Stage) (s : Stage) (post : List Stage)
    (z : Outside M k l pre s post) (y : Sample M k (2^(endSize k l pre))) : Score b :=
  fun w => s.scale*trialScore (ending old pre z.1.1) y w

def slotLaw (P : Sampler M k) (l : ℕ) (pre : List Stage) (s : Stage) := sampleLaw P (2^(endSize k l pre)) s.rate s.lower s.upper

def kernel (P : Sampler M k) (old : Names b l) (pre : List Stage) (s : Stage) (post : List Stage)
    (B : Score b) (ξ : ℕ → ℝ) (n : ℕ) : Measure (Score b) :=
  ((outsideLaw P l pre s post ξ).prod (Lax641446.DeletedBackgrounds.draws n (slotLaw P l pre s))).map
    (fun z => background old pre s post B z.1+∑ j, contribution old pre s post z.1 (z.2 j))

end

end Lax641446.CoarseBackground
end

-- Lax641446.DemandTemplate
section
namespace Lax641446.DemandTemplate
end Lax641446.DemandTemplate
end

-- Lax641446.ScoreFunding
section
namespace Lax641446.ScoreFunding

open Lax641446.DemandSlots

noncomputable section

structure StageChoice where
  replacement : ℚ
  batch : ℕ
  slots : ℕ
  scale : ℚ
  noise : ℚ

def StageChoice.stage (S : StageChoice) : Stage := ⟨S.slots,S.scale⟩

structure Parameters where
  T : ℝ
  stages : ℕ
  modes : ℕ
  degree : ℕ
  p : ℝ
  least : ℝ
  e : ℝ
  Δ : ℝ
  T_pos : 0 < T
  stages_pos : 0 < stages
  modes_pos : 0 < modes
  p_pos : 0 < p
  p_one : p ≤ 1
  least_pos : 0 < least
  e_pos : 0 < e
  delta_pos : 0 < Δ

namespace Parameters

variable (P : Parameters)

def budget := 1/(100*(P.stages:ℝ)*(P.modes+1))

def cap := P.budget*P.e/(4*P.T*(P.stages:ℝ)^2)

def families (J : ℕ) : ℝ := 2*P.modes*2^J

def matchRate (J : ℕ) (S : StageChoice) : ℝ := S.replacement/P.families J

def marked (J : ℕ) (S : StageChoice) : ℝ := min P.p (P.Δ*P.matchRate J S)

def displacement (S : StageChoice) : ℝ := 4*Real.sqrt (S.replacement/(P.p*P.stages))

/-- Bounds for each comparison at its assigned weight. The cumulative
comparison uses the uniform caps on displacement and noise. -/
structure Funded (J : ℕ) (Λ : ℝ) (S : StageChoice) : Prop where
  batch_pos : 0 < S.batch
  fits : 2*S.batch ≤ S.slots
  even : Even S.slots
  large : 4*P.degree ≤ S.slots
  rate_pos : 0 < S.replacement
  rate_half : (S.replacement:ℝ) ≤ 1/2
  rate_error : (S.replacement:ℝ) ≤ P.e
  scale_pos : 0 < S.scale
  scale_one : (S.scale:ℝ) ≤ 1
  scale_lower : 1 ≤ P.p*(S.scale:ℝ)^2*P.stages*S.slots
  scale_upper : P.p*(S.scale:ℝ)^2*P.stages*S.slots ≤ 4
  noise_pos : 0 < S.noise
  displacement_cap : P.displacement S ≤ P.cap
  noise_cap : (S.noise:ℝ) ≤ P.cap
  mark_cost : P.T/(P.marked J S) *
    (P.families J/(S.batch*(P.matchRate J S)*P.least)+2/(S.slots*P.p)) ≤ P.budget
  previous_cost : P.T*P.stages*Λ*(P.displacement S+S.noise) ≤ P.budget
  deletion_cost : P.T*P.stages*Λ*(S.batch*(S.scale:ℝ)+S.noise) ≤ P.budget
  shared_cost : P.T/(P.e*P.p*(S.scale:ℝ)^2)*S.noise ≤ P.budget
  endpoint_cost : P.T/((S.scale:ℝ)*P.Δ/(2:ℝ)^J)*S.noise ≤ P.budget

/-- New choices appear first, so the cell count and preceding noise use
only the part of the schedule that has already been fixed. -/
inductive Schedule (cells : List StageChoice → ℕ) (initial : ℚ) : List StageChoice → Prop
  | nil : Schedule cells initial []
  | cons {ss S} : Schedule cells initial ss →
      P.Funded (cells ss)
        (15*(cells ss:ℝ)/(8*((ss.head?.map StageChoice.noise).getD initial:ℚ))) S →
      Schedule cells initial (S::ss)

end Parameters

end

end Lax641446.ScoreFunding
end

-- Lax641446.FundedHistory
section
namespace Lax641446.FundedHistory

open MeasureTheory Lax641446.ScoreFunding Lax641446.ExteriorSelection Lax641446.PresentedTrials

open Lax641446.RoundedScores Lax641446.ScoreKeys

def live (S : StageChoice) : Lax641446.ScoreHistory.Stage where
  count := S.slots/2
  scale := S.scale
  rate := max 0 (min 1 (S.replacement:ℝ))
  lower := le_max_left _ _
  upper := max_le zero_le_one (min_le_left _ _)

def size (k : ℕ) (ss : List StageChoice) := (ss.map fun S => S.slots/2*(3*k)).sum

def cells (k : ℕ) (ss : List StageChoice) := 2^(size k ss)

structure Plan (U : Parameters) (k : ℕ) where
  initial : ℚ
  choices : List StageChoice
  initial_pos : 0 < initial
  initial_cap : (initial:ℝ) ≤ U.cap
  length : choices.length=U.stages
  funded : U.Schedule (cells k) initial choices
  admissible : Lax641446.DemandSlots.Admissible U.p (choices.map StageChoice.stage)

def Plan.history {U : Parameters} {k : ℕ} (A : Plan U k) := A.choices.reverse.map live

def Plan.radius {U : Parameters} {k : ℕ} (A : Plan U k) : ℕ → ℝ
  | 0 => A.initial
  | i+1 => ((A.choices.reverse[i]?).map StageChoice.noise).getD A.initial

end Lax641446.FundedHistory
end

-- Lax641446.MinorSlack
section
namespace Lax641446.MinorSlack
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

-- Lax641446.ScoreTestParameters
section
namespace Lax641446.ScoreTestParameters
end Lax641446.ScoreTestParameters
end

-- Lax641446.FormulaSchedule
section
namespace Lax641446.FormulaSchedule
end Lax641446.FormulaSchedule
end

-- Lax641446.FormulaDemand
section
namespace Lax641446.FormulaDemand
end Lax641446.FormulaDemand
end

-- Lax641446.ComparisonTemplates
section
namespace Lax641446.ComparisonTemplates
end Lax641446.ComparisonTemplates
end

-- Lax641446.CumulativeComparison
section
namespace Lax641446.CumulativeComparison

open MeasureTheory Lax641446.ScoreFunding Lax641446.FundedHistory Lax641446.ExteriorSelection

open Lax641446.ScoreHistory Lax641446.ScoreKeys Lax641446.RoundedScores Lax641446.PresentedTrials

open Lax641446.ComparisonTemplates Lax641446.FiniteWeights

noncomputable section

variable {b k : ℕ} {M : Tests b} {U : Parameters}

abbrev WorldPair (M : Tests b) (k : ℕ) (js : List Stage) :=
  Lax641446.FrozenScoreExperiment.Sample M k 0 js × Lax641446.HistoryNoise.Noise k 0 js

end

end Lax641446.CumulativeComparison
end

-- Lax641446.HistoryVariation
section
namespace Lax641446.HistoryVariation

open MeasureTheory Lax641446.ScoreHistory Lax641446.ScoreFunding Lax641446.FundedHistory Lax641446.ScoreKeys

open Lax641446.ScoreCells Lax641446.RoundedScores Lax641446.ExteriorSelection Lax641446.PresentedTrials

open Lax641446.CumulativeComparison Lax641446.ComparisonTemplates Lax641446.FiniteWeights

noncomputable section

def sizeAt (k : ℕ) : ℕ → List Stage → ℕ → ℕ
  | l, [], _ => l
  | l, _::_, 0 => l
  | l, s::js, t+1 => sizeAt k (nextSize k l s) js t
termination_by structural _ js _ => js

def levelNames {b k : ℕ} {M : Tests b} : {l : ℕ} → Names b l → (js : List Stage) → (t : ℕ) → World M k l js → Names b (sizeAt k l js t)
  | _, old, [], _, _ => old
  | _, old, _::_, 0, _ => old
  | _, old, _::js, t+1, x => levelNames (nextNames old x.1) js t x.2

variable {b k : ℕ} {M : Tests b} {U : Parameters}

end

end Lax641446.HistoryVariation
end

-- Lax641446.AdjacentNoise
section
namespace Lax641446.AdjacentNoise

open MeasureTheory Lax641446.ScoreHistory Lax641446.ScoreFunding Lax641446.FundedHistory Lax641446.ScoreKeys

open Lax641446.RoundedScores Lax641446.ExteriorSelection Lax641446.PresentedTrials

open Lax641446.CumulativeComparison Lax641446.ComparisonTemplates Lax641446.FiniteWeights

open scoped NNReal

noncomputable section

variable {b k : ℕ} {M : Tests b} {U : Parameters}

abbrev History (M : Tests b) (k : ℕ) (js : List Stage) := Lax641446.FrozenScoreExperiment.Sample M k 0 js

def score (js : List Stage) (j t : ℕ) (z : WorldPair M k js) : Score b :=
  Lax641446.FrozenScoreExperiment.score Fin.elim0 js (j+1) z.1 + Lax641446.HistoryNoise.shift Fin.elim0 js t z.1.2 z.2

def average (H : Plan U k) (j t : ℕ) (h : Score b → Bool) (x : History M k H.history) :=
  ∫ z, indicator (h (score H.history j t (x,z))) ∂Lax641446.HistoryNoise.noiseLaw k 0 H.history H.radius

end

end Lax641446.AdjacentNoise
end

-- Lax641446.PresentedForcing
section
namespace Lax641446.PresentedForcing

open MeasureTheory Lax641446.ScorePathMenu Lax641446.PresentedTrials Lax641446.ExteriorSelection

open scoped Classical ENNReal

noncomputable section

variable {b k : ℕ} {M : Tests b}

abbrev Trial (M : Tests b) (k J : ℕ) := Option (Tag M J) × Fresh b k

variable {X : Type} [MeasurableSpace X]

end

end Lax641446.PresentedForcing
end

-- Lax641446.HistoryMarks
section
namespace Lax641446.HistoryMarks
end Lax641446.HistoryMarks
end

-- Lax641446.ForcedHistory
section
namespace Lax641446.ForcedHistory

open MeasureTheory Lax641446.ScoreHistory Lax641446.FundedHistory Lax641446.ScoreFunding Lax641446.ScoreKeys

open Lax641446.PresentedTrials Lax641446.PresentedForcing Lax641446.ExteriorSelection Lax641446.ScorePathMenu

open Lax641446.RoundedScores Lax641446.AdjacentNoise Lax641446.HistoryMarks Lax641446.PrimaryScoreLaw

open Lax641446.ComparisonTemplates Lax641446.FiniteWeights

open scoped Classical NNReal

noncomputable section

variable {b k : ℕ} {M : Tests b} {U : Parameters}

abbrev Request (M : Tests b) := Option (Mode M × Bool)

def mode (req : Request M) : Mode M := req.elim (chosen (J:=0) none) Prod.fst

def force (req : Request M) {J : ℕ} (descriptor : Fin J → Bool) (y : Fresh b k) : Trial M k J :=
  match req with
  | none => (none,y)
  | some (m,side) => (some (m,descriptor,true),y.1,y.2.1,if side then 1 else 0)

def changeTrial : (l : ℕ) → (pre : List Stage) → (s : Stage) → (post : List Stage) →
    (i : Fin s.count) → Trial M k (2^(endSize k l pre)) →
    World M k l (pre++s::post) → World M k l (pre++s::post)
  | _, [], _, _, i, trial, x => (Function.update x.1 i ((x.1 i).1,trial),x.2)
  | l, q::qs, s, post, i, trial, x => (x.1,changeTrial (nextSize k l q) qs s post i trial x.2)

abbrev Draw (M : Tests b) (k N J : ℕ) (js : List Stage) := (History M k js × Fin N) × (Fin J → Bool) × Fresh b k

def rebuild {js : List Stage} (pre : List Stage) (s : Stage) (post : List Stage) (eq : js=pre++s::post)
    {N : ℕ} (slot : Fin N → Fin s.count) (req : Request M) (z : Draw M k N (2^(endSize k 0 pre)) js) : History M k js :=
  (z.1.1.1,eq.symm ▸ changeTrial 0 pre s post (slot z.1.2) (force req z.2.1 z.2.2) (eq ▸ z.1.1.2))

end

end Lax641446.ForcedHistory
end

-- Lax641446.FormulaCapture
section
namespace Lax641446.FormulaCapture

open MeasureTheory Lax641446.ScoreHistory Lax641446.ScoreCapture Lax641446.FundedHistory Lax641446.FormulaSchedule

open Lax641446.FormulaDemand Lax641446.ScoreTestParameters Lax641446.GapReduction Lax641446.FiniteWeights

open Lax641446.RoundedScores Lax641446.PrimaryScoreCoordinates Lax641446.DemandTemplate

noncomputable section

def halves (js : List Stage) (j : Fin js.length) := (js.get j).count

end

end Lax641446.FormulaCapture
end

-- Lax641446.HistoryProjection
section
namespace Lax641446.HistoryProjection

open MeasureTheory Lax641446.ScoreHistory Lax641446.ScoreKeys Lax641446.ScoreCells Lax641446.RoundedScores

open Lax641446.ScoreFunding Lax641446.FundedHistory Lax641446.ExteriorSelection Lax641446.PresentedTrials

open Lax641446.CumulativeComparison Lax641446.ComparisonTemplates Lax641446.FiniteWeights Lax641446.CellSmoothing

open Lax641446.ProjectedGradients

noncomputable section

variable {b k : ℕ} {M : Tests b} {U : Parameters}

def prefixShift (js : List Stage) : ℕ → WorldPair M k js → Score b
  | 0, _ => 0
  | t+1, z => Lax641446.HistoryNoise.shift Fin.elim0 js t z.1.2 z.2

def base (js : List Stage) (j t : ℕ) (z : WorldPair M k js) : Score b :=
  Lax641446.FrozenScoreExperiment.score Fin.elim0 js t z.1+prefixShift js j z

end

end Lax641446.HistoryProjection
end

-- Lax641446.FormulaComparisons
section
namespace Lax641446.FormulaComparisons

open MeasureTheory Lax641446.ScoreFunding Lax641446.FundedHistory Lax641446.ScoreHistory Lax641446.ScoreTestParameters

open Lax641446.FormulaSchedule Lax641446.GapReduction Lax641446.RoundedScores Lax641446.FiniteWeights

open Lax641446.ExteriorSelection Lax641446.ComparisonTemplates Lax641446.FormulaDemand

noncomputable section

variable {q k : ℕ} {U : Parameters}

def before (H : Plan U k) (j : Fin U.stages) := H.choices.reverse.take j

def afterStage (H : Plan U k) (j : Fin U.stages) := H.choices.reverse.drop (j+1)

def choice (H : Plan U k) (j : Fin U.stages) := H.choices.reverse[j.val]'(by simpa only [List.length_reverse,H.length] using j.isLt)

end

end Lax641446.FormulaComparisons
end

-- Lax641446.PrimaryPresentations
section
namespace Lax641446.PrimaryPresentations

open MeasureTheory Lax641446.ScoreMarginals Lax641446.ScoreNoiseSpectrum Lax641446.ScoreCapture

open Lax641446.ScoreAmplitudeBounds Lax641446.PrimaryScoreCoordinates Lax641446.PrimaryScoreLaw

open Lax641446.EntropyRounding Lax641446.ExteriorSelection Lax641446.PrefixLaws Lax641446.ScoreFreezing

open Lax641446.RoundedScores Lax641446.FiniteWeights

noncomputable section

variable {ι : Type} [Fintype ι] [DecidableEq ι] {X Y : ι → Type} [∀ i, MeasurableSpace (X i)] [∀ i, MeasurableSpace (Y i)]

abbrev Input (A : Type) : Bool → Type
  | false => A
  | true => ℝ

@[reducible] instance inputSpace (A : Type) [MeasurableSpace A] : (d : Bool) → MeasurableSpace (Input A d)
  | false => inferInstanceAs (MeasurableSpace A)
  | true => inferInstanceAs (MeasurableSpace ℝ)

variable {A : Type} [Fintype A] [MeasurableSpace A] [MeasurableSingletonClass A] {b M : ℕ} {h : Fin M → ℕ}

def field (P : Law A) : (d : Bool) → Measure (Input A d)
  | false => (pmf P).toMeasure
  | true => amplitude

abbrev raw (P : Law A) (c : Coord h) := field P c.2

end

end Lax641446.PrimaryPresentations
end

-- Lax641446.PrimaryHistories
section
namespace Lax641446.PrimaryHistories

open MeasureTheory Lax641446.ScoreHistory Lax641446.ScoreCapture Lax641446.ScoreCells

open Lax641446.RoundedScores Lax641446.PresentedTrials Lax641446.PrimaryPresentations

open Lax641446.ExteriorSelection Lax641446.FormulaCapture Lax641446.FiniteWeights

open Lax641446.PrimaryScoreCoordinates Lax641446.FormulaComparisons

noncomputable section

variable {b k : ℕ} {M : Tests b}

abbrev HalfSlot (js : List Stage) := (j : Fin js.length) × Fin (halves js j)

abbrev Labels (b k : ℕ) (js : List Stage) := (c : Coord (halves js)) → Input (Program b k) c.2

def halvesEquiv {n : ℕ} (h : Fin n → ℕ) :
    ((j : Fin n) × Fin (h j)) ⊕ ((j : Fin n) × Fin (h j)) ≃ Slot h :=
  (Equiv.sigmaSumDistrib (fun j => Fin (h j)) (fun j => Fin (h j))).symm.trans
    (Equiv.sigmaCongrRight fun j => finSumFinEquiv.trans (finCongr (two_mul (h j)).symm))

def withPrimary : (l : ℕ) → (js : List Stage) → (HalfSlot js → Program b k × ℝ) →
    World M k l js → World M k l js
  | _, [], _, x => x
  | l, s::js, z, x =>
    (fun i => (z ⟨0,i⟩,(x.1 i).2), withPrimary (nextSize k l s) js (fun i => z ⟨i.1.succ,i.2⟩) x.2)

def rebuild (js : List Stage) (x : Labels b k js) (y : Lax641446.FrozenScoreExperiment.Sample M k 0 js) :
    Lax641446.FrozenScoreExperiment.Sample M k 0 js :=
  let v := fun i : Slot (halves js) => (x (i,false),x (i,true))
  let i := halvesEquiv (halves js)
  (withPrimary 0 js (fun z => v (i (.inl z))) y.1, withPrimary 0 js (fun z => v (i (.inr z))) y.2)

end

end Lax641446.PrimaryHistories
end

-- Lax641446.ForcedProjections
section
namespace Lax641446.ForcedProjections

open MeasureTheory Lax641446.ScoreHistory Lax641446.ScoreFunding Lax641446.FundedHistory

open Lax641446.PresentedTrials Lax641446.ExteriorSelection Lax641446.RoundedScores

open Lax641446.PrimaryHistories Lax641446.ForcedHistory Lax641446.ScoreCapture

open Lax641446.PrimaryPresentations Lax641446.FormulaCapture Lax641446.FormulaComparisons

noncomputable section

variable {b k : ℕ} {M : Tests b} {U : Parameters} {H : Plan U k}

structure Test (H : Plan U k) (M : Tests b) where
  pre : List Stage
  stage : Stage
  post : List Stage
  split : H.history=pre++stage::post
  count : ℕ
  pos : 0<count
  slot : Fin count → Fin stage.count
  req : Request M

abbrev Test.Extra (D : Test H M) := (Fin (2^(endSize k 0 D.pre)) → Bool) × Fresh b k

def Test.indexLaw (D : Test H M) := (Lax641446.PrimaryScoreLaw.pmf
  (Lax641446.FourCalibration.uniform (Fin D.count) ⟨⟨0,D.pos⟩⟩)).toMeasure

def Test.extraLaw (D : Test H M) (P : Sampler M k) : Measure D.Extra :=
  (Lax641446.PrimaryScoreLaw.pmf (Lax641446.FourCalibration.uniform
    (Fin (2^(endSize k 0 D.pre)) → Bool) inferInstance)).toMeasure.prod (freshLaw P (mode D.req))

abbrev History (H : Plan U k) (M : Tests b) := Lax641446.AdjacentNoise.History M k H.history

def Test.draw (D : Test H M) (z : (Labels b k H.history × Fin D.count) × History H M × D.Extra) : History H M :=
  Lax641446.ForcedHistory.rebuild D.pre D.stage D.post D.split D.slot D.req
    ((Lax641446.PrimaryHistories.rebuild H.history z.1.1 z.2.1,z.1.2),z.2.2)

def Test.value (D : Test H M) (P : Sampler M k) (g : Score b → Bool) (t : ℕ) (i : Fin D.count) (x : Labels b k H.history) :=
  ∫ y, Lax641446.AdjacentNoise.average H D.pre.length t g (D.draw ((x,i),y))
    ∂(Lax641446.FrozenScoreExperiment.law P 0 H.history).prod (D.extraLaw P)

end

end Lax641446.ForcedProjections
end

-- Lax641446.RedrawnSlot
section
namespace Lax641446.RedrawnSlot

open MeasureTheory Lax641446.ScoreHistory Lax641446.ScoreFunding Lax641446.FundedHistory

open Lax641446.PresentedTrials Lax641446.PresentedForcing Lax641446.ExteriorSelection

open Lax641446.RoundedScores Lax641446.PrimaryHistories Lax641446.ForcedHistory

open Lax641446.ScoreCapture Lax641446.FormulaCapture Lax641446.ForcedProjections

noncomputable section

variable {b k : ℕ} {M : Tests b} {U : Parameters} {H : Plan U k}

def change {js : List Stage} (pre : List Stage) (s : Stage) (post : List Stage) (eq : js=pre++s::post)
    (i : Fin s.count) (x : Lax641446.AdjacentNoise.History M k js) (d : Trial M k (2^(endSize k 0 pre))) :
    Lax641446.AdjacentNoise.History M k js :=
  (x.1,eq.symm ▸ changeTrial 0 pre s post i d (eq ▸ x.2))

def position : (pre : List Stage) → (s : Stage) → (post : List Stage) → Fin s.count → HalfSlot (pre++s::post)
  | [], _, post, i => ⟨(0 : Fin (post.length+1)),i⟩
  | _::pre, s, post, i => let j := position pre s post i; ⟨j.1.succ,j.2⟩

def active {js : List Stage} (pre : List Stage) (s : Stage) (post : List Stage) (eq : js=pre++s::post) (i : Fin s.count) :=
  halvesEquiv (halves js) (.inr (eq.symm ▸ position pre s post i))

def label (D : Test H M) (i : Fin D.count) := active D.pre D.stage D.post D.split (D.slot i)

end

end Lax641446.RedrawnSlot
end

-- Lax641446.SharedStages
section
namespace Lax641446.SharedStages

open MeasureTheory Lax641446.ScoreHistory Lax641446.ScoreFunding Lax641446.FundedHistory

open Lax641446.PresentedTrials Lax641446.ExteriorSelection Lax641446.RoundedScores

open Lax641446.PrimaryHistories Lax641446.ScoreCapture Lax641446.FormulaCapture

open Lax641446.ForcedProjections Lax641446.ScoreFreezing Lax641446.FormulaComparisons

open Lax641446.ScoreAmplitudeBounds Lax641446.ScoreMarginals

noncomputable section

open scoped Classical

variable {b k : ℕ} {M : Tests b} {U : Parameters} {H : Plan U k}

abbrev Index (D : Fin U.stages → Test H M) := (j : Fin U.stages) × Fin (D j).count

structure Family (H : Plan U k) (M : Tests b) where
  test : Fin U.stages → Test H M
  actual : ∀ j,
    let pre := (before H j).map live
    let stage := live (choice H j)
    let post := (afterStage H j).map live
    ∃ (eq : H.history=pre++stage::post) (pos : 0<stage.count),
      test j=⟨pre,stage,post,eq,stage.count,pos,id,none⟩
  level : ∀ j, (test j).pre.length=j.val
  shared : ∀ j, (test j).req=none
  indices : Index test ≃ HalfSlot H.history
  labels : ∀ i, Lax641446.RedrawnSlot.label (test i.1) i.2=halvesEquiv (halves H.history) (.inr (indices i))
  rate : ∀ j, (test j).stage.rate≤1/2 ∧ (test j).stage.rate≤U.e
  scale : ∀ j, 1/2≤(test j).count*(test j).stage.scale^2*U.p*U.stages ∧ (test j).count*(test j).stage.scale^2*U.p*U.stages≤2

def first (n : ℕ) : Half n :=
  let e : Fin n ↪ Fin (2*n) := (Function.Embedding.inl (β:=Fin n)).trans (finSumFinEquiv.trans (finCongr (two_mul n).symm)).toEmbedding
  ⟨Finset.univ.map e,Finset.mem_powersetCard.mpr ⟨Finset.subset_univ _,by simp⟩⟩

def exterior (js : List Stage) := frozen (fun j => first (halves js j))

def Family.slot (D : Family H M) (i : Index D.test) := Lax641446.RedrawnSlot.label (D.test i.1) i.2

def Family.captured (D : Family H M) (P : Sampler M k) (f : Labels b k H.history → ℝ) (i : Index D.test) :=
  basic (Lax641446.PrimaryPresentations.raw P.primary) (exterior H.history) (D.slot i) f

def Family.response (D : Family H M) (P : Sampler M k) (g : Score b → Bool) (fine : Bool) (i : Index D.test) :=
  let t := D.test i.1
  D.captured P (t.value P g (if fine then t.pre.length+1 else t.pre.length) i.2) i

def Family.project (D : Family H M) (P : Sampler M k) (v : Index D.test → Labels b k H.history → ℝ) (i : Index D.test) :=
  reveal (Lax641446.PrimaryPresentations.raw P.primary) (both (exterior H.history) (D.slot i)) (v i)

end

end Lax641446.SharedStages
end

-- Lax641446.ExteriorCoordinates
section
namespace Lax641446.ExteriorCoordinates

open MeasureTheory Lax641446.ScoreHistory Lax641446.ScoreKeys Lax641446.ScoreCells Lax641446.HistoryNoise

open Lax641446.RoundedScores Lax641446.ExteriorSelection Lax641446.PresentedTrials

open Lax641446.PrimaryHistories Lax641446.ForcedProjections Lax641446.ScoreCapture Lax641446.FormulaCapture

open Lax641446.ScoreMarginals Lax641446.SharedStages Lax641446.ScoreFunding Lax641446.FundedHistory

open scoped Classical

noncomputable section

variable {b k l : ℕ} {M : Tests b} {U : Parameters} {H : Plan U k}

def frozenScore (js : List Stage) (x : Labels b k js) (w : Assignment b) :=
  ∑ i : HalfSlot js, let j := halvesEquiv (halves js) (.inl i)
                     (js.get i.1).scale*x (j,true)*Lax641446.FiniteWeights.indicator ((x (j,false)).eval w)

end

end Lax641446.ExteriorCoordinates
end

-- Lax641446.GoodScoreStage
section
namespace Lax641446.GoodScoreStage

open MeasureTheory

noncomputable section

structure Observation where
  Ω : Type
  measurable : MeasurableSpace Ω
  law : Measure Ω
  probability : IsProbabilityMeasure law
  coarse : Ω → ℝ
  clipped : Ω → ℝ
  exterior : Ω → ℝ
  coarse_m : Measurable coarse
  clipped_m : Measurable clipped
  exterior_m : Measurable exterior
  difference_int : Integrable (fun x => (clipped x - coarse x)^2) law

attribute [instance] Observation.measurable Observation.probability

end

end Lax641446.GoodScoreStage
end

-- Lax641446.ScoreStageOrientation
section
namespace Lax641446.ScoreStageOrientation

open MeasureTheory

open scoped Classical

noncomputable section

def normOne {I : Type} [Fintype I] (x : I → ℝ) := ∑ i, |x i|

end

end Lax641446.ScoreStageOrientation
end

-- Lax641446.HistoryGradients
section
namespace Lax641446.HistoryGradients

open MeasureTheory Lax641446.ScoreHistory Lax641446.HistoryNoise Lax641446.ScoreKeys Lax641446.ScoreCells

open Lax641446.RoundedScores Lax641446.ExteriorSelection Lax641446.CellSmoothing Lax641446.FrozenScoreExperiment

open Lax641446.HistoryProjection Lax641446.CumulativeComparison Lax641446.ProjectedGradients Lax641446.FiniteWeights

open Lax641446.ScoreFunding Lax641446.FundedHistory Lax641446.PresentedTrials

noncomputable section

variable {b k n : ℕ} {M : Tests b} {U : Parameters}

def lookup {Ω : Type} (B : Ω → Score b) (c : Ω → Assignment b → Fin n) (h : Score b → Bool) (z : Ω × Vec n) :=
  indicator (h (fun w => B z.1 w+z.2 (c z.1 w)))

def average {js : List Stage} (ξ : ℕ → ℝ) (t : ℕ) (B : WorldPair M k js → Score b)
    (c : WorldPair M k js → Assignment b → Fin n) (h : Score b → Bool)
    (x : Lax641446.FrozenScoreExperiment.Sample M k 0 js) (i : Fin n) :=
  ∫ r, gradient (ξ t) (fun v => lookup B c h ((x,r),v)) 0 i ∂noiseLaw k 0 js ξ

end

end Lax641446.HistoryGradients
end

-- Lax641446.GradientChain
section
namespace Lax641446.GradientChain

open MeasureTheory Lax641446.ScoreHistory Lax641446.HistoryNoise Lax641446.ScoreKeys Lax641446.ScoreCells

open Lax641446.RoundedScores Lax641446.ExteriorSelection Lax641446.CellSmoothing Lax641446.HistoryGradients

open Lax641446.HistoryProjection Lax641446.CumulativeComparison Lax641446.ScoreStageOrientation

open Lax641446.ScoreFunding Lax641446.FundedHistory Lax641446.PresentedTrials Lax641446.FormulaComparisons

noncomputable section

variable {b k : ℕ} {M : Tests b} {U : Parameters}

def count (k : ℕ) (js : List Stage) (t : ℕ) := 2^(Lax641446.HistoryVariation.sizeAt k 0 js t)-1+1

def normalize (n : ℕ) : Fin (2^n) ≃ Fin (2^n-1+1) :=
  finCongr (by have h : 0<2^n := Nat.pow_pos (by decide); omega)

def label (js : List Stage) (t : ℕ) (z : WorldPair M k js) (w : Assignment b) : Fin (count k js t) :=
  normalize _ (cell (Lax641446.HistoryVariation.levelNames Fin.elim0 js t z.1.2) w)

def vector (H : Plan U k) (h : Score b → Bool) (t : ℕ) :=
  average (k:=k) H.radius t (base (M:=M) H.history t t) (label H.history t) h

variable {H : Plan U k} {j : Fin U.stages}

end

end Lax641446.GradientChain
end

-- Lax641446.GradientEnvelope
section
namespace Lax641446.GradientEnvelope

open MeasureTheory Lax641446.ScoreHistory Lax641446.ScoreFunding Lax641446.FundedHistory

open Lax641446.PresentedTrials Lax641446.ExteriorSelection Lax641446.RoundedScores

open Lax641446.PrimaryHistories Lax641446.ScoreCapture Lax641446.FormulaCapture

open Lax641446.FormulaComparisons Lax641446.ScoreAmplitudeBounds Lax641446.ScoreMarginals

open Lax641446.ScoreStageOrientation Lax641446.GradientChain Lax641446.PrimaryPresentations

open scoped Classical

noncomputable section

variable {b k : ℕ} {M : Tests b} {U : Parameters}

def fixed (js : List Stage) : Finset (Coord (halves js)) := Finset.univ.filter fun c => c.1 ∈ Lax641446.SharedStages.exterior js

def conditional (H : Plan U k) (P : Sampler M k) (S : Finset (Coord (halves H.history)))
    (f : Lax641446.FrozenScoreExperiment.Sample M k 0 H.history → ℝ) :=
  reveal (raw P.primary) S (fun x => ∫ y, f (rebuild H.history x y) ∂Lax641446.FrozenScoreExperiment.law P 0 H.history)

def upper (H : Plan U k) (P : Sampler M k) (h : Score b → Bool) (x : Labels b k H.history) :=
  Finset.univ.sup' Finset.univ_nonempty (fun i : Fin (U.stages+1) => conditional H P (background (Lax641446.SharedStages.exterior H.history))
    (fun y => normOne (vector (M:=M) H h i.val y)) x)

def outer (H : Plan U k) (P : Sampler M k) (h : Score b → Bool) :=
  reveal (raw P.primary) (fixed H.history) (upper H P h)

end

end Lax641446.GradientEnvelope
end

-- Lax641446.SelectedStage
section
namespace Lax641446.SelectedStage

open MeasureTheory Lax641446.ScoreHistory Lax641446.ScoreFunding Lax641446.FundedHistory

open Lax641446.PresentedTrials Lax641446.ExteriorSelection Lax641446.RoundedScores

open Lax641446.ForcedProjections Lax641446.PrimaryHistories Lax641446.SharedStages

open Lax641446.FormulaComparisons Lax641446.GradientChain Lax641446.GradientEnvelope Lax641446.PrimaryPresentations

open Lax641446.ScoreStageOrientation Lax641446.FormulaCapture

open scoped Classical

noncomputable section

variable {b k : ℕ} {M : Tests b} {U : Parameters} {H : Plan U k}

def coarse (D : Family H M) (P : Sampler M k) (h : Score b → Bool) (j : Fin U.stages)
    (i : Fin (D.test j).count) (x : Labels b k H.history) :=
  D.project P (D.response P h false) ⟨j,i⟩ x/(D.test j).stage.scale

def chance (D : Family H M) (P : Sampler M k) (h : Score b → Bool) (j : Fin U.stages) (γ B : ℝ) :=
  ((D.test j).indexLaw.prod (Measure.pi (raw (h:=halves H.history) P.primary))).real
    {z | γ ≤ |coarse D P h j z.1 z.2| ∧ outer H P h z.2≤B}

end

end Lax641446.SelectedStage
end

-- Lax641446.SharedLookupKernel
section
namespace Lax641446.SharedLookupKernel

open MeasureTheory Lax641446.ScoreHistory Lax641446.ScoreKeys Lax641446.ScoreCells Lax641446.HistoryNoise

open Lax641446.RoundedScores Lax641446.ExteriorSelection Lax641446.PresentedTrials

open Lax641446.PrimaryHistories Lax641446.ForcedProjections Lax641446.ScoreCapture Lax641446.FormulaCapture

open Lax641446.ScoreMarginals Lax641446.SharedStages Lax641446.ScoreFunding Lax641446.FundedHistory

open Lax641446.ExteriorCoordinates Lax641446.FiniteWeights

open scoped Classical

noncomputable section

variable {b k l : ℕ} {M : Tests b} {U : Parameters} {H : Plan U k}

def backgroundLaw (D : Test H M) (P : Sampler M k) (x : Labels b k H.history) : Measure (Score b) :=
  Lax641446.CoarseBackground.kernel P Fin.elim0 D.pre D.stage D.post (frozenScore H.history x) H.radius (D.stage.count-1)

def value (D : Test H M) (P : Sampler M k) (h : Score b → Bool) (x : Labels b k H.history)
    (r : Predicate b) (a : ℝ) :=
  ∫ B, indicator (h (Lax641446.DeletedBackgrounds.translate D.stage.scale a r B)) ∂backgroundLaw D P x

def response (D : Test H M) (P : Sampler M k) (h : Score b → Bool) (x : Labels b k H.history)
    (r : Predicate b) (a : ℝ) :=
  (value D P h x r a-∫ u, value D P h x r u ∂Lax641446.PrimaryScoreLaw.amplitude)/D.stage.scale

end

end Lax641446.SharedLookupKernel
end

-- Lax641446.PredicateSignal
section
namespace Lax641446.PredicateSignal

open MeasureTheory Lax641446.ScoreHistory Lax641446.ScoreFunding Lax641446.FundedHistory

open Lax641446.PresentedTrials Lax641446.ExteriorSelection Lax641446.RoundedScores

open Lax641446.ForcedProjections Lax641446.PrimaryHistories Lax641446.SharedStages

open Lax641446.GradientEnvelope Lax641446.PrimaryPresentations Lax641446.WidthThreshold

open Lax641446.FiniteWeights Lax641446.EntropyRounding Lax641446.FormulaCapture

noncomputable section

open scoped Classical

variable {b k : ℕ} {M : Tests b} {U : Parameters} {H : Plan U k}

def mass (t : Test H M) (P : Sampler M k) (h : Score b → Bool) (γ B : ℝ) (x : Labels b k H.history) :=
  if outer H P h x ≤ B then mean (vertical M none)
    (fun r => ∫ a, indicator (decide (γ≤|Lax641446.SharedLookupKernel.response t P h x r a|)) ∂Lax641446.PrimaryScoreLaw.amplitude) else 0

axiom distribution (D : Family H M) (P : Sampler M k) (h : Score b → Bool) (mh : Measurable h)
    (mv : Measurable (outer H P h)) (j : Fin U.stages) (γ B : ℝ) :
    let η := Measure.pi (raw (h:=halves H.history) P.primary)
    Integrable (mass (D.test j) P h γ B) η ∧ Lax641446.SelectedStage.chance D P h j γ B =
      ∫ x, mass (D.test j) P h γ B x ∂η

end

end Lax641446.PredicateSignal
end
