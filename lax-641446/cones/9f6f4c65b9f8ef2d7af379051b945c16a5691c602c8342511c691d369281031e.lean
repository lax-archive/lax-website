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

def disagree (b c : Bool) : ℝ := if b = c then 0 else 1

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

theorem grid_measurable (A m : ℕ) : Measurable (gridIndex A m) := by
  let clamp (i : ℕ) : Fin (2*A*m+1) := ⟨min i (2*A*m),(min_le_right _ _).trans_lt (Nat.lt_succ_self _)⟩
  have step : Measurable (fun x : ℝ => (x+A)*m+1/2) := by fun_prop
  exact (measurable_of_countable clamp).comp step.nat_floor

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

def Literal.eval (v : ℕ → Bool) (l : Literal) : Bool :=
  if l.positive then v l.index else !(v l.index)

def Clause.eval (v : ℕ → Bool) (c : Clause) : Bool :=
  c.first.eval v || c.second.eval v || c.third.eval v

def Satisfiable (F : Formula) : Prop :=
  ∃ v : ℕ → Bool, ∀ c ∈ F, c.eval v = true

def Literal.encode (l : Literal) : BitString := l.positive :: encodeNat l.index

def Clause.encode (c : Clause) : BitString :=
  c.first.encode ++ c.second.encode ++ c.third.encode

def encodeFormula (F : Formula) : BitString :=
  encodeNat F.length ++ F.flatMap Clause.encode

def formulaSize (F : Formula) : ℕ := (encodeFormula F).length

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

def p := M.system.honest^(M.context+1)

def expected (s : Fin (M.context+1) → Fin M.system.types) := ∏ i, M.system.target (s i)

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

def certain {α : Type} [Fintype α] (x : α) : Law α where
  weight y := if x=y then 1 else 0
  nonnegative y := by split <;> norm_num
  total := by simp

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

def unitPred {b : ℕ} : Predicate b := fun _ => true

def productLaw {b : ℕ} (P : Law (Predicate b)) (n : ℕ) :=
  mapLaw (sampled (fun _ : Fin n => P)) conjunction

end

end Lax641446.PrefixLaws
end

-- Lax641446.ConditionalComparisons
section
namespace Lax641446.ConditionalComparisons

open Lax641446.ExteriorSelection Lax641446.EntropyRounding Lax641446.PrefixLaws

open scoped Classical

noncomputable section

/-- The distinguished type and the comparisons obtained by replacing one predicate by true. -/
structure Anchor {b : ℕ} (S : Primitive b) where
  top : Fin S.types
  law : S.law top = certain unitPred
  target : S.target top = 1
  toTop : ∀ s, ∃ k, S.left k = s ∧ S.right k = top

end

end Lax641446.ConditionalComparisons
end

-- Lax641446.TagDichotomy
section
namespace Lax641446.TagDichotomy

open Lax641446.ExteriorSelection Lax641446.FiniteWeights

open scoped BigOperators

noncomputable section

abbrev EvenTargets := Bool × Bool × Bool

def answers (F : Fin 4 → Bool → Bool) (t : EvenTargets) : Fin 4 → Bool :=
  ![F 0 t.1, F 1 t.2.1, F 2 t.2.2, F 3 (t.1 ^^ (t.2.1 ^^ t.2.2))]

structure Four (q : ℕ) where
  seeds : ℕ
  law : Law (Fin seeds)
  query : Fin seeds → Fin 4 → Fin q

namespace Four

variable {q : ℕ} (D : Four q)

end Four

end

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

def target (t : EvenTargets) := answers (fun _ a => a) t

def matchEvent {b q : ℕ} (D : Four q) (L : Fin q → Bool → Predicate b) (e : Fin D.seeds) (t : EvenTargets) :=
  conjunction fun i => L (D.query e i) (target t i)

def draw {q : ℕ} (D : Four q) := joint D.law (uniform EvenTargets inferInstance)

def event {b q : ℕ} (D : Four q) (L : Fin q → Bool → Predicate b) (sg : Bool)
    (x : Fin D.seeds × EvenTargets) : Predicate b :=
  if sg then matchEvent D L x.1 x.2 else fun y => !(matchEvent D L x.1 x.2 y)

def selected {b q : ℕ} (D : Four q) (L : Fin q → Bool → Predicate b) (sg : Bool)
    (i : Fin 4) (x : Fin D.seeds × EvenTargets) :=
  L (D.query x.1 i) (if sg then target x.2 i else !(target x.2 i))

def endpoints {b q : ℕ} (D : Four q) (L : Fin q → Bool → Predicate b) (sg : Bool)
    (i : Fin 4) (x : Fin D.seeds × EvenTargets) :=
  if sg then (event D L sg x,selected D L sg i x) else (selected D L sg i x,event D L sg x)

end

end Lax641446.FourCalibration
end

-- Lax641446.TripleCalibration
section
namespace Lax641446.TripleCalibration

open Lax641446.ExteriorSelection Lax641446.EntropyRounding Lax641446.FiniteWeights

open Lax641446.PrefixLaws Lax641446.TagDichotomy Lax641446.FourCalibration

open scoped Classical BigOperators

noncomputable section

abbrev Sample (q : ℕ) := (Fin q × Fin q) × (Bool × Bool)

def indices (q : ℕ) (hq : 0 < q) := uniform (Fin q) ⟨⟨0,hq⟩⟩

def draws (q : ℕ) (hq : 0 < q) := joint (joint (indices q hq) (indices q hq))
  (joint (uniform Bool inferInstance) (uniform Bool inferInstance))

def bits (a : Bool × Bool) := ![a.1,a.2,a.1 ^^ a.2]

def lit {b q : ℕ} (L : Fin q → Bool → Predicate b) (Y : Fin q → Fin q → Bool → Predicate b)
    (x : Fin q × Fin q) : Fin 3 → Bool → Predicate b := ![L x.1,L x.2,Y x.1 x.2]

def choose {b q : ℕ} (L : Fin q → Bool → Predicate b) (Y : Fin q → Fin q → Bool → Predicate b)
    (sg : Bool) (i : Fin 3) (x : Sample q) := lit L Y x.1 i (if sg then bits x.2 i else !(bits x.2 i))

def hit {b q : ℕ} (L : Fin q → Bool → Predicate b) (Y : Fin q → Fin q → Bool → Predicate b)
    (sg : Bool) (x : Sample q) : Predicate b :=
  let m := conjunction (fun i : Fin 3 => choose L Y true i x)
  if sg then m else fun a => !(m a)

def comparison {b q : ℕ} (L : Fin q → Bool → Predicate b) (Y : Fin q → Fin q → Bool → Predicate b)
    (sg : Bool) (i : Fin 3) (x : Sample q) :=
  if sg then (hit L Y sg x,choose L Y sg i x) else (choose L Y sg i x,hit L Y sg x)

end

end Lax641446.TripleCalibration
end

-- Lax641446.SumRectangles
section
namespace Lax641446.SumRectangles

open Lax641446.ExteriorSelection Lax641446.EntropyRounding Lax641446.PrefixLaws

open Lax641446.TagDichotomy Lax641446.FourCalibration Lax641446.FiniteWeights

open scoped Classical BigOperators

noncomputable section

def cross {q : ℕ} (D : Four q) : Four (q*q) where
  seeds := D.seeds*D.seeds
  law := mapLaw (joint D.law D.law) finProdFinEquiv
  query e i := finProdFinEquiv (D.query (finProdFinEquiv.symm e).1 i,D.query (finProdFinEquiv.symm e).2 i)

def sums {b q : ℕ} (Y : Fin q → Fin q → Bool → Predicate b) (e : Fin (q*q)) :=
  Y (finProdFinEquiv.symm e).1 (finProdFinEquiv.symm e).2

end

end Lax641446.SumRectangles
end

-- Lax641446.OrdinaryDecoding
section
namespace Lax641446.OrdinaryDecoding

open Lax641446.RoundedScores Lax641446.ExteriorSelection Lax641446.FiniteWeights

open scoped Classical

noncomputable section

def literal {b : ℕ} (q : Fin b) (a : Bool) : Predicate b := fun y => decide (y q = a)

def sumLiteral {b : ℕ} (i j : Fin b) (a : Bool) : Predicate b := fun y => decide ((y i ^^ y j) = a)

structure Test (b : ℕ) where
  seeds : ℕ
  law : Law (Fin seeds)
  arity : ℕ
  query : Fin seeds → Fin arity → Fin b
  passes : Fin seeds → (Fin arity → Bool) → Bool

namespace Test

variable {b : ℕ} (T : Test b)

def answers (y : Assignment b) (e : Fin T.seeds) : Fin T.arity → Bool := fun i => y (T.query e i)

def event (e : Fin T.seeds) (a : Fin T.arity → Bool) : Predicate b :=
  fun y => T.passes e a && decide (a = T.answers y e)

end Test

end

end Lax641446.OrdinaryDecoding
end

-- Lax641446.LineSupport
section
namespace Lax641446.LineSupport
end Lax641446.LineSupport
end

-- Lax641446.MaskedParity
section
namespace Lax641446.MaskedParity

open Lax641446.ExteriorSelection Lax641446.TagDichotomy Lax641446.FourCalibration

open Lax641446.PrefixLaws Lax641446.EntropyRounding

open scoped Classical BigOperators

noncomputable section

abbrev Times (K : Type) := Fin 4 ↪ K

def denominator {K : Type} [Field K] (t : Times K) (i : Fin 4) :=
  ∏ j ∈ Finset.univ.erase i, (t i-t j)

def weight {K : Type} [Field K] (t : Times K) (i : Fin 4) : Kˣ :=
  (Units.mk0 (denominator t i) (Finset.prod_ne_zero_iff.mpr fun _ hj =>
    sub_ne_zero.mpr (fun eq => (Finset.mem_erase.mp hj).1 (t.injective eq).symm)))⁻¹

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

abbrev Seed := (Times P.K × P.space) × (P.space × P.Kˣ)

def raw : Law P.Seed := joint (joint (uniform _ P.fourTimes) P.directions) (uniform _ inferInstance)

def position (t : Times P.K) (h : P.space) (i : Fin 4) : (P.space × P.Kˣ) ≃ Fin b :=
  ((Equiv.addRight (t i • h)).prodCongr (Equiv.mulRight (weight t i))).trans P.label

def four : Four b where
  seeds := Fintype.card P.Seed
  law := mapLaw P.raw (Fintype.equivFin P.Seed)
  query e i :=
    let s := (Fintype.equivFin P.Seed).symm e
    P.position s.1.1 s.1.2 i s.2

def encode (ℓ : P.K →+ ZMod 2) (f : P.space → P.K) (i : Fin b) : Bool :=
  let x := P.label.symm i
  decide (ℓ ((x.2:P.K)*f x.1) ≠ 0)

end Presentation

end

end Lax641446.MaskedParity
end

-- Lax641446.QuadraticLines
section
namespace Lax641446.QuadraticLines

open Lax641446.MaskedParity

open scoped Classical BigOperators

noncomputable section

variable {K V : Type} [Field K] [AddCommGroup V] [Module K V]

def Line (f : V → K) (x h : V) : Prop :=
  ∃ p : Polynomial K, p.natDegree ≤ 2 ∧ ∀ a : K, p.eval a = f (x+a • h)

end

end Lax641446.QuadraticLines
end

-- Lax641446.CleanRelations
section
namespace Lax641446.CleanRelations

open Lax641446.QuadraticLines Lax641446.MaskedParity Lax641446.ExteriorSelection

open Lax641446.EntropyRounding Lax641446.LineSupport

open scoped Classical BigOperators

noncomputable section

def eventProb {A : Type} [Fintype A] (D : Law A) (p : A → Prop) : ℝ :=
  mean D (fun a => if p a then 1 else 0)

end

end Lax641446.CleanRelations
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

structure Model {b : ℕ} (P : Presentation b) (μ : ℝ) where
  d : ℕ
  n : ℕ
  m : ℕ
  nonempty : Nonempty (Fin m)
  u : Fin m → Vec P.K d
  label : Blocks u n ≃ₗ[P.K] P.space
  directions : P.directions = sampledLaw u nonempty label
  pencilRate : ℝ
  evaluation : Submodule P.K (Fin m → P.K)
  rows : ∀ i, (fun j => u j i) ∈ evaluation
  standard : ∀ i, ∃ j, u j = Pi.single i 1
  norm : EvaluationPencil.NormControl evaluation pencilRate
  spatial : pencilRate+1/(Fintype.card P.K:ℝ) ≤ μ
  mask : 2/((Fintype.card P.Kˣ:ℝ)-2) ≤ μ
  bit : P.K →+ ZMod 2
  nontrivial_bit : ∃ a, bit a≠0

end

end Lax641446.RankWalk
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

def Uniform (T : Questions P) : Prop :=
  ∀ i (g : P.space → ℝ), mean T.law (fun e => g (T.query e i)) = 𝔼 x, g x

def rejection (T : Questions P) (f : P.space → P.K) : ℝ :=
  eventProb T.law (fun e => ¬T.check e (fun i => f (T.query e i)))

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

def lineTest : Questions P :=
  let id := Fintype.equivFin (P.space × P.space)
  let time := Fintype.equivFin P.K
  { seeds := Fintype.card (P.space × P.space)
    law := mapLaw (joint (uniform _ inferInstance) P.directions) id
    arity := Fintype.card P.K
    query := fun e i => (id.symm e).1 + time.symm i • (id.symm e).2
    check := fun _ v => ∃ p : Polynomial P.K, p.natDegree ≤ 2 ∧ ∀ s : P.K, p.eval s = v (time s) }

end

end Lax641446.FieldQuestions
end

-- Lax641446.PrimitiveFamily
section
namespace Lax641446.PrimitiveFamily

open Lax641446.ExteriorSelection Lax641446.OrdinaryDecoding Lax641446.RoundedScores

open Lax641446.TagDichotomy Lax641446.FourCalibration Lax641446.ConditionalComparisons

open Lax641446.SumRectangles Lax641446.FiniteWeights

open Lax641446.TripleCalibration Lax641446.EntropyRounding Lax641446.PrefixLaws

open scoped Classical BigOperators

noncomputable section

structure BitSystem (b : ℕ) where
  bits_pos : 0 < b
  questions : MaskedParity.Presentation b
  mixing : ℝ
  small : mixing ≤ 1/10^6
  walk : RankWalk.Model questions mixing
  extras : ℕ
  ordinary : Fin extras → FieldQuestions.Questions questions
  uniform : ∀ j, FieldQuestions.Uniform questions (ordinary j)

abbrev BitSystem.count {b : ℕ} (D : BitSystem b) := D.extras+1

def BitSystem.fieldTest {b : ℕ} (D : BitSystem b) : Fin D.count → FieldQuestions.Questions D.questions :=
  Fin.cases (FieldQuestions.lineTest D.questions) D.ordinary

def BitSystem.test {b : ℕ} (D : BitSystem b) (j : Fin D.count) :=
  FieldQuestions.binary D.questions D.walk.bit (D.fieldTest j)

abbrev BitSystem.B {b : ℕ} (D : BitSystem b) : ℝ := Fintype.card D.questions.Kˣ

abbrev BitSystem.four {b : ℕ} (D : BitSystem b) := D.questions.four

/-- Soundness on exactly quadratic corrected oracles for the formula-dependent field laws. -/
structure FieldGap {b : ℕ} (D : BitSystem b) (η : ℝ) : Prop where
  correctable : ∃ δ : ℝ, 0 < δ ∧ η ≤ δ^2 ∧
    2*δ+D.mixing < (1/1000)/2 ∧
    δ+D.mixing < 1-4*(1/1000)-4*δ-2/(Fintype.card D.questions.Kˣ:ℝ) ∧
    27*(1/1000)+5*δ < 1 ∧
    ∀ (H : Finset D.questions.space) (f : D.questions.space → D.questions.K),
      (∀ (a : D.questions.Kˣ) (h : D.questions.space), (a:D.questions.K) • h ∈ H ↔ h∈H) →
      CleanRelations.eventProb D.questions.directions (fun h => h∉H) ≤ δ →
      (∀ x, ∀ h∈H, QuadraticLines.Line f x h) →
      ∃ j : Fin D.extras, η+2*(D.ordinary j).arity*δ < FieldQuestions.rejection D.questions (D.ordinary j) f

structure SampleType (b : ℕ) where
  law : Law (Predicate b)
  target : ℝ
  range : 0 ≤ target ∧ target ≤ 1

structure PairType (b : ℕ) where
  pair : Law (Predicate b × Predicate b)
  value : Bool → ℝ
  range : ∀ side, 0 ≤ value side ∧ value side ≤ 1
  ordered : ∀ p, 0 < pair.weight p → ∀ y, p.1 y=true → p.2 y=true

inductive Name (k : ℕ) where
  | zero
  | one
  | literal (paired : Bool)
  | tuple (paired : Bool) (positive : Bool)
  | triple (positive : Bool)
  | ordinary (j : Fin k)
  deriving DecidableEq, Fintype

inductive Order (k : ℕ) (ar : Fin k → ℕ) where
  | tuple (paired : Bool) (positive : Bool) (i : Fin 4)
  | triple (positive : Bool) (i : Fin 3)
  | ordinary (query : (j : Fin k) × Fin (ar j))
  deriving DecidableEq, Fintype

abbrev Node (k : ℕ) (ar : Fin k → ℕ) := Name k ⊕ (Order k ar × Bool)

abbrev Arrow (k : ℕ) (ar : Fin k → ℕ) := Order k ar ⊕ Node k ar

def address {k : ℕ} {ar : Fin k → ℕ} := Fintype.equivFin (Node k ar)

def arrow {k : ℕ} {ar : Fin k → ℕ} := Fintype.equivFin (Arrow k ar)

def anchorPair {b : ℕ} (P : Law (Predicate b)) : Law (Predicate b × Predicate b) where
  weight v := if v.2=unitPred then P.weight v.1 else 0
  nonnegative v := by split <;> first | exact P.nonnegative _ | exact le_rfl
  total := by rw [Fintype.sum_prod_type]; simpa using P.total

theorem fst_weight {α β : Type} [Fintype α] [Fintype β] (P : Law (α × β)) (a : α) :
    (mapLaw P Prod.fst).weight a = ∑ b, P.weight (a,b) := by
  simp only [mapLaw,Fintype.sum_prod_type]; rw [Finset.sum_comm]; simp

theorem snd_weight {α β : Type} [Fintype α] [Fintype β] (P : Law (α × β)) (b : β) :
    (mapLaw P Prod.snd).weight b = ∑ a, P.weight (a,b) := by
  simp [mapLaw,Fintype.sum_prod_type]

def chooseType {b k : ℕ} {ar : Fin k → ℕ} (P : Name k → SampleType b) (E : Order k ar → PairType b) :
    Node k ar → SampleType b
  | .inl n => P n
  | .inr (i,sg) => ⟨mapLaw (E i).pair (if sg then Prod.snd else Prod.fst),(E i).value sg,(E i).range sg⟩

def rawPair {b k : ℕ} {ar : Fin k → ℕ} (P : Name k → SampleType b) (E : Order k ar → PairType b) :
    Arrow k ar → Law (Predicate b × Predicate b)
  | .inl i => (E i).pair
  | .inr s => anchorPair (chooseType P E s).law

def side {k : ℕ} {ar : Fin k → ℕ} (sg : Bool) : Arrow k ar → Node k ar
  | .inl i => .inr (i,sg)
  | .inr s => if sg then .inl .one else s

def package {b k : ℕ} {ar : Fin k → ℕ} (P : Name k → SampleType b) (E : Order k ar → PairType b)
    (unit : (P .one).law=certain unitPred) : Primitive b where
  types := Fintype.card (Node k ar)
  mix := uniform _ ⟨address (.inl .one : Node k ar)⟩
  positive i := by
    have z : 0 < Fintype.card (Node k ar) := Fintype.card_pos_iff.mpr ⟨.inl .one⟩
    simp only [Lax641446.FourCalibration.uniform,Fintype.card_fin]; positivity
  law i := (chooseType P E (address.symm i)).law
  target i := (chooseType P E (address.symm i)).target
  range i := (chooseType P E (address.symm i)).range
  orders := Fintype.card (Arrow k ar)
  left e := address (side false (arrow.symm e))
  right e := address (side true (arrow.symm e))
  pair e := rawPair P E (arrow.symm e)
  fst_law e r := by
    simp only [Equiv.symm_apply_apply]; cases arrow.symm e with
    | inl i => exact (fst_weight (E i).pair r).symm
    | inr s => simp [side,rawPair,anchorPair]
  snd_law e r := by
    simp only [Equiv.symm_apply_apply]; cases arrow.symm e with
    | inl i => exact (snd_weight (E i).pair r).symm
    | inr s =>
      simp only [side,ite_true,chooseType,unit,rawPair,anchorPair,certain]
      by_cases eq : r=unitPred
      · simp [eq,Law.total]
      · simp [eq,Ne.symm eq]
  inclusion e r r' he y hy := by
    cases eq : arrow.symm e with
    | inl i =>
      rw [eq] at he; exact (E i).ordered (r,r') he y hy
    | inr s =>
      rw [eq] at he
      have hr : r'=unitPred := by by_contra ne; simp [rawPair,anchorPair,ne] at he
      rw [hr]; rfl

theorem support_map {α β : Type} [Fintype α] [Fintype β] (P : Law α) (f : α → β) (y : β)
    (pos : 0 < (mapLaw P f).weight y) : ∃ x, f x=y := by
  by_contra! ne; simp [mapLaw,ne] at pos

def fromSamples {b : ℕ} {α : Type} [Fintype α] (P : Law α) (f : α → Predicate b × Predicate b)
    (target : Bool → ℝ) (range : ∀ s, 0 ≤ target s ∧ target s ≤ 1)
    (incl : ∀ x y, (f x).1 y=true → (f x).2 y=true) : PairType b :=
  ⟨mapLaw P f,target,range,fun e he => by obtain ⟨x,rfl⟩ := support_map P f e he; exact incl x⟩

def ordinaryDraw {b : ℕ} (T : Test b) := joint T.law (uniform (Fin T.arity → Bool) inferInstance)

def bitLaw {b q : ℕ} (hq : 0 < q) (L : Fin q → Bool → Predicate b) :=
  mapLaw (joint (indices q hq) (uniform Bool inferInstance)) (fun p => L p.1 p.2)

def tuples {b q : ℕ} (D : Four q) (L : Fin q → Bool → Predicate b) (sg : Bool) : SampleType b :=
  ⟨mapLaw (draw D) (event D L sg),if sg then 1/8 else 7/8,by cases sg <;> norm_num⟩

def typeOf {b : ℕ} (D : BitSystem b) : Name D.count → SampleType b
  | .zero => ⟨certain (fun _ => false),0,by norm_num⟩
  | .one => ⟨certain unitPred,1,by norm_num⟩
  | .literal false => ⟨bitLaw D.bits_pos literal,1/2,by norm_num⟩
  | .literal true => ⟨bitLaw (Nat.mul_pos D.bits_pos D.bits_pos) (sums sumLiteral),1/2,by norm_num⟩
  | .tuple false sg => tuples D.four literal sg
  | .tuple true sg => tuples (cross D.four) (sums sumLiteral) sg
  | .triple sg => ⟨mapLaw (draws b D.bits_pos) (hit literal sumLiteral sg),if sg then 1/4 else 3/4,by cases sg <;> norm_num⟩
  | .ordinary j =>
    let T := D.test j
    ⟨mapLaw (ordinaryDraw T) (fun x => T.event x.1 x.2),1/(2:ℝ)^T.arity,
      ⟨by positivity,(div_le_one (by positivity)).mpr (one_le_pow₀ (by norm_num))⟩⟩

theorem tuple_order {b q : ℕ} (D : Four q) (L : Fin q → Bool → Predicate b)
    (opposite : ∀ i a y, L i (!a) y=true → L i a y=false) (sg : Bool) (i : Fin 4) (x) (y) :
    (endpoints D L sg i x).1 y=true → (endpoints D L sg i x).2 y=true := by
  cases sg with
  | true =>
    intro h; change (decide (∀ t, L (D.query x.1 t) (target x.2 t) y=true))=true at h
    exact (of_decide_eq_true h) i
  | false =>
    intro h
    suffices no : decide (∀ t, L (D.query x.1 t) (target x.2 t) y=true)=false by
      change (Bool.not (decide (∀ t, L (D.query x.1 t) (target x.2 t) y=true))) = true; rw [no]; rfl
    apply decide_eq_false; intro all; exact Bool.noConfusion ((all i).symm.trans (opposite _ _ _ h))

def fourOrder {b q : ℕ} (D : Four q) (L : Fin q → Bool → Predicate b)
    (opposite : ∀ i a y, L i (!a) y=true → L i a y=false) (sg : Bool) (i : Fin 4) : PairType b :=
  fromSamples (draw D) (endpoints D L sg i) (fun right => if right=sg then 1/2 else if sg then 1/8 else 7/8)
    (fun right => by cases right <;> cases sg <;> norm_num) (tuple_order D L opposite sg i)

theorem lit_opposite {b : ℕ} (q : Fin b) (a : Bool) (y : Assignment b) : literal q (!a) y=true → literal q a y=false := by
  cases a <;> cases eq : y q <;> simp [literal,eq]

theorem sum_opposite {b : ℕ} (q : Fin (b*b)) (a : Bool) (y : Assignment b) :
    sums sumLiteral q (!a) y=true → sums sumLiteral q a y=false := by
  cases a <;> simp [sums,sumLiteral]

theorem triple_order {b : ℕ} (sg : Bool) (i : Fin 3) (x : Sample b) (y : Assignment b) :
    (comparison literal sumLiteral sg i x).1 y=true → (comparison literal sumLiteral sg i x).2 y=true := by
  cases sg with
  | true =>
    intro h; change decide (∀ t, choose literal sumLiteral true t x y=true)=true at h
    exact (of_decide_eq_true h) i
  | false =>
    intro h
    suffices no : decide (∀ t, choose literal sumLiteral true t x y=true)=false by
      change (Bool.not (decide (∀ t, choose literal sumLiteral true t x y=true))) = true; rw [no]; rfl
    apply decide_eq_false; intro all; have atI := all i
    have opposite (j : Fin 3) (a : Bool) : lit literal sumLiteral x.1 j (!a) y=true → lit literal sumLiteral x.1 j a y=false := by
      fin_cases j
      · exact lit_opposite x.1.1 a y
      · exact lit_opposite x.1.2 a y
      · change sumLiteral x.1.1 x.1.2 (!a) y=true → sumLiteral x.1.1 x.1.2 a y=false
        cases a <;> simp [sumLiteral]
    exact Bool.noConfusion (atI.symm.trans (opposite i _ h))

def orderOf {b : ℕ} (D : BitSystem b) : Order D.count (fun j => (D.test j).arity) → PairType b
  | .tuple false sg i => fourOrder D.four literal lit_opposite sg i
  | .tuple true sg i => fourOrder (cross D.four) (sums sumLiteral) sum_opposite sg i
  | .triple sg i => fromSamples (draws b D.bits_pos) (comparison literal sumLiteral sg i)
      (fun right => if right=sg then 1/2 else if sg then 1/4 else 3/4)
      (fun right => by cases right <;> cases sg <;> norm_num) (triple_order sg i)
  | .ordinary ⟨j,i⟩ =>
    let T := D.test j
    fromSamples (ordinaryDraw T) (fun x => (T.event x.1 x.2,literal (T.query x.1 i) (x.2 i)))
      (fun right => if right then 1/2 else 1/(2:ℝ)^T.arity)
      (fun right => by cases right
                       · exact ⟨by positivity,(div_le_one (by positivity)).mpr (one_le_pow₀ (by norm_num))⟩
                       · norm_num)
      (fun x y yes => by
        simp only [Test.event,Bool.and_eq_true,decide_eq_true_eq] at yes
        change decide (y (T.query x.1 i)=x.2 i)=true
        exact decide_eq_true (congrFun yes.2.symm i))

def system {b : ℕ} (D : BitSystem b) := package (typeOf D) (orderOf D) rfl

end

end Lax641446.PrimitiveFamily
end

-- Lax641446.RareConjunction
section
namespace Lax641446.RareConjunction

open Lax641446.ExteriorSelection Lax641446.ConditionalComparisons

noncomputable section

def epsilon (p lower : ℝ) (t : ℕ) := min (p^t) (lower*p^t/(2*(t:ℝ)^2))

def budget {s k : ℕ} (weight : Fin s → ℝ) (left right : Fin k → Fin s) (A e rate u : ℝ) :=
  (∑ i, (e+rate)/(A*weight i)) + ∑ i, (e/weight (left i)+e/weight (right i)+u)/A

def envelope {s k : ℕ} (weight : Fin s → ℝ) (left right : Fin k → Fin s)
    (p w lower upper bound : ℝ) (t : ℕ) :=
  let J := t/2
  let L := Real.log (1/p)
  let u := 1/(t:ℝ)^2
  let rate := (upper/lower)*(1/Real.sqrt J)+u
  let loss := u+rate/w
  let ent := (L+Real.log (1+bound*(upper+1)))/J +
    ((2*L)*((t:ℝ)*p^t)+2*p^t)*((upper+1)/lower) +
    (u+2*L/t) + (1+Real.log (1/w))*(rate/w)
  budget weight left right (1/p) (loss+2*ent) rate u

structure Parameters {b : ℕ} (M : Tests b) where
  anchor : Anchor M.system
  honest_lt : M.system.honest < 1
  length : 4 ≤ M.context+1
  error : M.error ≤ epsilon M.system.honest M.lower (M.context+1)
  slack : envelope M.system.mix.weight M.system.left M.system.right M.system.honest
    (M.system.mix.weight anchor.top) M.lower M.upper M.bound (M.context+1) < M.tolerance

end

end Lax641446.RareConjunction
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

def target {b : ℕ} (M : Tests b) : Vertical M → ℝ
  | none => M.p
  | some s => M.expected s

def ordered {b : ℕ} (M : Tests b) (j : Ordered M) : Law (Predicate b × Predicate b) :=
  mapLaw (joint (M.system.pair j.1) (sampled (fun i => M.system.law (j.2 i))))
    (fun x => (conjunction (Fin.cons x.1.1 x.2),conjunction (Fin.cons x.1.2 x.2)))

def downward {α : Type} [Fintype α] (P : Law (α × α)) (f : α → ℝ) :=
  mean P (fun e => max (f e.1-f e.2) 0)

/-- The amplitude and the common widths at the good stage, before drawing a threshold. -/
structure Data {b : ℕ} (M : Tests b) (T ν : ℝ) (Ω : Type) [MeasurableSpace Ω] where
  law : Measure Ω
  probability : IsProbabilityMeasure law
  amplitude : Measure ℝ
  amplitude_probability : IsProbabilityMeasure amplitude
  v : Ω → ℝ
  width : Ω → Predicate b → ℝ
  g : Ω → Predicate b → ℝ → ℝ
  γ : ℝ
  Δ : ℝ
  intensity : ℝ
  gamma_pos : 0 < γ
  delta_nonneg : 0 ≤ Δ
  upper : 16/γ ≤ M.upper
  lower : 8*M.lower*(T+1) ≤ intensity
  delta_signal : 80*Δ/γ ≤ intensity*M.p/2
  delta_error : (M.upper*M.p/M.error+1) *
    ((16*(Fintype.card (Vertical M):ℝ)+80*(Fintype.card (Ordered M):ℝ))*Δ/γ) ≤ 2*M.lower*M.p*(T+1)
  v_nonneg : ∀ z, 0 ≤ v z
  v_int : Integrable v law
  v_mean : (∫ z, v z ∂law) ≤ (T+1)*ν
  signal_int : Integrable (fun z => if v z ≤ M.bound then mean (vertical M none)
    (fun r => ∫ a, indicator (decide (γ ≤ |g z r a|)) ∂amplitude) else 0) law
  signal : intensity*M.p*ν ≤ ∫ z, (if v z ≤ M.bound then mean (vertical M none)
    (fun r => ∫ a, indicator (decide (γ ≤ |g z r a|)) ∂amplitude) else 0) ∂law
  g_measurable : ∀ z r, Measurable (g z r)
  loss_int : ∀ z r, Integrable (fun a => max (|g z r a|-width z r) 0) amplitude
  width_loss_int : Integrable (fun z => mean (vertical M none)
    (fun r => ∫ a, max (|g z r a|-width z r) 0 ∂amplitude)) law
  width_loss : (∫ z, mean (vertical M none) (fun r => ∫ a, max (|g z r a|-width z r) 0 ∂amplitude) ∂law) ≤ 40*Δ*ν
  vertical_error : Vertical M → Ω → ℝ
  vertical_int : ∀ s, Integrable (vertical_error s) law
  vertical_nonneg : ∀ s z, 0 ≤ vertical_error s z
  vertical_bound : ∀ s z, mean (vertical M s) (fun r => |width z r|) ≤ 4*target M s*v z+vertical_error s z
  vertical_mean : ∀ s, (∫ z, vertical_error s z ∂law) ≤ 4*Δ*ν
  order_int : ∀ j, Integrable (fun z => downward (ordered M j) (width z)) law
  order_mean : ∀ j, (∫ z, downward (ordered M j) (width z) ∂law) ≤ 20*Δ*ν

end

end Lax641446.WidthThreshold
end

-- Lax641446.AnalyticSoundness
section
namespace Lax641446.AnalyticSoundness

open Lax641446.RoundedScores Lax641446.ExteriorSelection Lax641446.FiniteWeights MeasureTheory

/-- The ordinary bit tests, the numerical repetition parameters, and the exterior estimates
for a Boolean lookup whose score cost is at most 100 times κ times its variance. -/
def Negative (X : Source) (κ : ℕ) : Prop :=
  ∃ (D : PrimitiveFamily.BitSystem X.bits) (η : ℝ) (M : Tests X.bits),
  M.system = PrimitiveFamily.system D ∧
  (0 ≤ M.tolerance ∧ M.tolerance ≤ 1/10^8) ∧
  (∀ j, (2:ℝ)^(D.test j).arity*(1+(D.test j).arity+416*(D.test j).arity*D.B)*M.tolerance < η) ∧
  PrimitiveFamily.FieldGap D η ∧
  Nonempty (RareConjunction.Parameters M) ∧
  ∀ h : Score X.bits → Bool, Measurable h →
    let m := X.demand.average (fun s x => indicator (h (X.demandScore s x)))
    let ν := m*(1-m)
    0 < ν → X.comparison.average (fun s x => disagree (h (X.first s x)) (h (X.second s x))) ≤ 100*κ*ν →
    ∃ (Ω : Type) (_ : MeasurableSpace Ω), Nonempty (WidthThreshold.Data M (100*κ) ν Ω)

end Lax641446.AnalyticSoundness
end

-- Lax641446.FiniteSeedLaws
section
namespace Lax641446.FiniteSeedLaws

open Lax641446.ExteriorSelection Lax641446.PrimitiveFamily Lax641446.PrefixLaws

open scoped Classical

noncomputable section

abbrev rationalField := (algebraMap ℚ ℝ).fieldRange

def RationalLaw {Z : Type} [Fintype Z] (P : Law Z) := ∀ z, P.weight z ∈ rationalField

structure Input {b : ℕ} (D : BitSystem b) : Prop where
  directions : RationalLaw D.questions.directions
  ordinary : ∀ i, RationalLaw (D.ordinary i).law

end

end Lax641446.FiniteSeedLaws
end

-- Lax641446.CellSmoothing
section
namespace Lax641446.CellSmoothing
end Lax641446.CellSmoothing
end

-- Lax641446.ScoreMarginals
section
namespace Lax641446.ScoreMarginals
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

def scales (stages : List Stage) : List ℝ :=
  stages.flatMap (fun j => List.replicate j.size j.scale)

/-- Squared scale bounds of Section 6, together with the bound on each summand. -/
def Admissible (p : ℝ) (stages : List Stage) : Prop :=
  0 ≤ p ∧ p ≤ 1 ∧ 0 < stages.length ∧ ∀ j ∈ stages,
    |j.scale| ≤ 1 ∧ 1 ≤ p*j.scale^2*stages.length*j.size ∧
    p*j.scale^2*stages.length*j.size ≤ 4

def BoundedOnIntervals (f : ℝ → ℝ) : Prop :=
  ∀ R : ℝ, 0 ≤ R → ∃ B : ℝ, ∀ x, |x| ≤ R → |f x| ≤ B

end

end Lax641446.DemandSlots
end

-- Lax641446.TruthSlots
section
namespace Lax641446.TruthSlots

open Lax641446.ExteriorSelection Lax641446.PrimitiveFamily Lax641446.RoundedScores

open Lax641446.DemandSlots Lax641446.EntropyRounding Lax641446.PrefixLaws Lax641446.FiniteWeights

open MeasureTheory

noncomputable section

def slot {b : ℕ} (L : Law (Predicate b)) (s : ℝ) (F : Score b → ℝ) (B : Score b) :=
  (1/2)*F B+(1/4)*mean L (fun r => ∫ u in (-1:ℝ)..1, F (fun w => B w+s*u*indicator (r w)))

def stack {b : ℕ} (L : Law (Predicate b)) : List ℝ → (Score b → ℝ) → Score b → ℝ
  | [], F, B => F B
  | s::ss, F, B => slot L s (stack L ss F) B

def repeated {b : ℕ} (D : BitSystem b) (n : ℕ) := productLaw (mixture (system D)) n

/-- The bit-test completeness witness, the actual primary-slot law, and its comparison cost. -/
def Positive (X : Source) : Prop :=
  ∃ (D : BitSystem X.bits) (f : D.questions.space → D.questions.K)
    (t : ℕ) (stages : List Stage),
    (∀ x h, 0 < D.questions.directions.weight h → ∃ p : Polynomial D.questions.K,
      p.natDegree ≤ 2 ∧ ∀ a : D.questions.K, p.eval a = f (x+a • h)) ∧
    (∀ j e, 0 < (D.ordinary j).law.weight e → (D.ordinary j).check e (fun i => f ((D.ordinary j).query e i))) ∧
    Admissible ((system D).honest^t) stages ∧
    (∀ (w : Assignment X.bits) (g : ℝ → ℝ), Measurable g → BoundedOnIntervals g →
      X.demand.average (fun s x => g (X.demandScore s x w)) =
      stack (repeated D t) (scales stages) (fun B => g (B w)) 0) ∧
    X.comparison.average (fun s x => |X.first s x (D.questions.encode D.walk.bit f)-X.second s x (D.questions.encode D.walk.bit f)|) ≤ 4

end

end Lax641446.TruthSlots
end

-- Lax641446.PrimaryScoreLaw
section
namespace Lax641446.PrimaryScoreLaw

open Lax641446.ExteriorSelection Lax641446.RoundedScores Lax641446.FiniteWeights

open Lax641446.DemandSlots Lax641446.TruthSlots MeasureTheory Set

noncomputable section

def amplitude : Measure ℝ :=
  ENNReal.ofReal (1/2) • Measure.dirac 0 +
  ENNReal.ofReal (1/4) • volume.restrict (Ioc (-1 : ℝ) 1)

theorem amplitudeMass : amplitude Set.univ = 1 := by
  simp only [amplitude, Measure.add_apply, Measure.smul_apply, Measure.dirac_apply_of_mem (mem_univ _),
    Measure.restrict_apply_univ, Real.volume_Ioc, smul_eq_mul, mul_one]
  rw [← ENNReal.ofReal_mul (by norm_num), ← ENNReal.ofReal_add (by norm_num) (by positivity)]
  norm_num

def radius (ss : List ℝ) : ℝ := (ss.map abs).sum

end

end Lax641446.PrimaryScoreLaw
end

-- Lax641446.PrimaryScoreCoordinates
section
namespace Lax641446.PrimaryScoreCoordinates

open MeasureTheory Lax641446.ExteriorSelection Lax641446.RoundedScores Lax641446.FiniteWeights

open Lax641446.PrimaryScoreLaw Lax641446.ScoreCapture Lax641446.ScoreMarginals Lax641446.ScoreNoiseSpectrum

noncomputable section

variable {b M : ℕ} {h : Fin M → ℕ}

def addSlots (ss : List ℝ) (r : Fin ss.length → Predicate b) (a : Fin ss.length → ℝ) (B : Score b) : Score b :=
  fun w => B w + ∑ j, ss.get j*a j*indicator (r j w)

end

end Lax641446.PrimaryScoreCoordinates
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

def modes (M : Tests b) := Fintype.card (Vertical M)+2*Fintype.card (Ordered M)+2

def draw (M : Tests b) : Mode M → Law (Predicate b × Predicate b)
  | .inl v => mapLaw (vertical M v) fun r => (r,r)
  | .inr (.inl (j,_)) => ordered M j
  | .inr (.inr _) => mapLaw (vertical M none) fun r => (r,r)

end

end Lax641446.ScorePathMenu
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

-- Lax641446.PresentedTrials
section
namespace Lax641446.PresentedTrials

open MeasureTheory Lax641446.ScoreCells Lax641446.PrimitivePrograms Lax641446.ExteriorSelection

open Lax641446.ScorePathMenu Lax641446.PrimaryScoreLaw Lax641446.PrefixLaws Lax641446.WidthThreshold

open Lax641446.RoundedScores Lax641446.ScoreKeys

noncomputable section

variable {b k : ℕ}

structure Sampler (M : Tests b) (k : ℕ) where
  primary : Law (Program b k)
  fresh : Mode M → Law (Program b k × Program b k)
  primary_law : mapLaw primary Program.eval = vertical M none
  fresh_law : ∀ m, mapLaw (fresh m) pairEval = draw M m

/-- One finite uniform public draw realizes each complete program law. -/
structure UniformSeeds {M : Tests b} {k : ℕ} (P : Sampler M k) where
  count : ℕ
  positive : 0<count
  primary : Fin count → Program b k
  primary_eq : mapLaw (Lax641446.FourCalibration.uniform (Fin count) ⟨⟨0,positive⟩⟩) primary=P.primary
  freshCount : Mode M → ℕ
  freshPos : ∀ m, 0<freshCount m
  fresh : ∀ m, Fin (freshCount m) → Program b k × Program b k
  fresh_eq : ∀ m, mapLaw (Lax641446.FourCalibration.uniform (Fin (freshCount m)) ⟨⟨0,freshPos m⟩⟩) (fresh m)=P.fresh m

end

end Lax641446.PresentedTrials
end

-- Lax641446.DemandTemplate
section
namespace Lax641446.DemandTemplate

open MeasureTheory Lax641446.NumericalExperiments Lax641446.ScoreKeys Lax641446.ScoreCells

open Lax641446.FiniteWeights Lax641446.PrimaryScoreCoordinates Lax641446.PrimaryScoreLaw

open Lax641446.RoundedScores Lax641446.ExteriorSelection Lax641446.PrefixLaws

open scoped Classical

noncomputable section

abbrev Seeds (d n : ℕ) := Fin n → Fin d

abbrev Pattern (k n : ℕ) := Fin n → Cube k → Bool

abbrev LocalTable (a g : ℕ) := Cube a → Fin g

def decodeSeed (d n : ℕ) : Fin (Fintype.card (Seeds d n)) ≃ Seeds d n :=
  (finCongr (by simp [Seeds] : Fintype.card (Seeds d n) = d^n)).trans finFunctionFinEquiv.symm

def names {b k d n a : ℕ} (draw : Fin d → Program b k) (s : Seeds d n) : Names b a :=
  fun i => if h : i.val<n*k then
    let j := finProdFinEquiv.symm (⟨i.val,h⟩ : Fin (n*k))
    (draw (s j.1)).names j.2
  else none

def numerical {k a : ℕ} (ss : List ℝ) (fit : ss.length*k≤a) (p : Pattern k ss.length)
    (v : Fin ss.length → ℝ) (row : Cube a) :=
  ∑ j, ss.get j*v j*indicator (p j (fun i => row ((finProdFinEquiv (j,i)).castLE fit)))

def score {b k d : ℕ} (ss : List ℝ) (draw : Fin d → Program b k) (s : Seeds d ss.length)
    (v : Fin ss.length → ℝ) : Score b := addSlots ss (fun i => (draw (s i)).eval) v 0

theorem numerical_m {k a : ℕ} (ss : List ℝ) (fit : ss.length*k≤a) (p : Pattern k ss.length) (row : Cube a) :
    Measurable (fun v => numerical ss fit p v row) :=
  Finset.measurable_fun_sum _ fun j _ => (measurable_const.mul (measurable_pi_apply j)).mul measurable_const

def template {b k d q : ℕ} (C : Coding b q) (ss : List ℝ) (hd : 0<d) (draw : Fin d → Program b k)
    (fit : ss.length*k≤C.arity) : Template q where
  seeds := Fintype.card (Seeds d ss.length)
  patterns := Fintype.card (Pattern k ss.length)
  slots := Fintype.card (LocalTable C.arity (2*C.radius*C.mesh+1))
  dimension := ss.length
  seed _ := 1/(Fintype.card (Seeds d ss.length):ℚ)
  nonnegative _ := by positivity
  normalized := by
    have nd : (d:ℚ)≠0 := by positivity
    simp [nd]
  pattern s := Fintype.equivFin _ (fun i => (draw (decodeSeed d ss.length s i)).test : Pattern k ss.length)
  law _ := Measure.pi (fun _ : Fin ss.length => amplitude)
  finite _ := by
    have : IsProbabilityMeasure amplitude := ⟨amplitudeMass⟩
    infer_instance
  outcome t v := Fintype.equivFin (LocalTable C.arity (2*C.radius*C.mesh+1))
    (fun row => gridIndex C.radius C.mesh (numerical ss fit ((Fintype.equivFin _).symm t) v row))
  measurable t := (measurable_of_finite _).comp (measurable_pi_lambda _ fun row =>
    (Lax641446.ScoreKeys.grid_measurable C.radius C.mesh).comp (numerical_m ss fit _ row))
  key s j := let desc := (names draw (decodeSeed d ss.length s),(Fintype.equivFin (LocalTable C.arity (2*C.radius*C.mesh+1))).symm j)
             C.number ⟨evaluate desc,⟨desc,rfl⟩⟩

end

end Lax641446.DemandTemplate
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

def stages (js : List Stage) : List Lax641446.DemandSlots.Stage := js.map (fun j => ⟨2*j.count,j.scale⟩)

end

end Lax641446.FrozenScoreExperiment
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

end Lax641446.FundedHistory
end

-- Lax641446.FormulaAddresses
section
namespace Lax641446.FormulaAddresses
end Lax641446.FormulaAddresses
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

-- Lax641446.MatrixQuestions
section
namespace Lax641446.MatrixQuestions
end Lax641446.MatrixQuestions
end

-- Lax641446.PencilPresentation
section
namespace Lax641446.PencilPresentation
end Lax641446.PencilPresentation
end

-- Lax641446.FormulaTests
section
namespace Lax641446.FormulaTests

open Lax641446.PencilPresentation Lax641446.PrimitiveFamily Lax641446.MaskedParity Lax641446.QuadraticLines

open Lax641446.FormulaAddresses Lax641446.GapReduction Lax641446.MatrixQuestions

open scoped BigOperators Classical

noncomputable section

def tolerance : ℝ := 1/10^12

end

end Lax641446.FormulaTests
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

open Lax641446.PrimitiveFamily Lax641446.ExteriorSelection Lax641446.RareConjunction

open scoped Classical

/-- Numerical data shared by the score experiments for every input formula. -/
structure Common where
  power : ℕ
  queries : ℕ
  length : ℕ
  modes : ℕ
  hit : ℝ
  least : ℝ
  tolerance : ℝ
  error : ℝ
  length_ge : 4 ≤ length
  modes_pos : 0 < modes
  hit_pos : 0 < hit
  hit_one : hit ≤ 1
  hit_rational : ∃ r : ℚ, (r:ℝ)=hit
  least_pos : 0 < least
  least_one : least ≤ 1
  least_rational : ∃ r : ℚ, (r:ℝ)=least
  tolerance_pos : 0 < tolerance
  tolerance_small : tolerance ≤ 1/10^8
  error_pos : 0 < error

/-- Formula-specific predicate laws and a sampler using the common number of queries. -/
structure Presentation (C : Common) (mix lower upper bound : ℝ) (F : Lax641446.GapReduction.Formula) where
  bits : ℕ
  D : BitSystem bits
  M : Tests bits
  sampler : Lax641446.PresentedTrials.Sampler M C.queries
  publicSeeds : Lax641446.PresentedTrials.UniformSeeds sampler
  seed_laws : Lax641446.FiniteSeedLaws.Input D
  polynomial : bits ≤ (2*(3*Lax641446.GapReduction.formulaSize F+1))^C.power
  mixing : D.mixing ≤ mix
  source : M.system=system D
  length_eq : M.context+1=C.length
  modes_eq : Lax641446.ScorePathMenu.modes M=C.modes
  hit_eq : M.p=C.hit
  floor : ∀ v, 0<Lax641446.WidthThreshold.target M v → C.least≤Lax641446.WidthThreshold.target M v
  rational_target : ∀ v, ∃ r : ℚ, (r:ℝ)=Lax641446.WidthThreshold.target M v
  lower_eq : M.lower=lower
  upper_eq : M.upper=upper
  bound_eq : M.bound=bound
  tolerance_eq : M.tolerance=C.tolerance
  error_eq : M.error=C.error
  parameters : Nonempty (Parameters M)
  slack : ∀ j, (2:ℝ)^(D.test j).arity*(1+(D.test j).arity+416*(D.test j).arity*D.B)*C.tolerance<Lax641446.FormulaTests.tolerance
  yes : Lax641446.GapReduction.Satisfiable F → ∃ f : D.questions.space → D.questions.K,
    (∀ x h, 0<D.questions.directions.weight h → Lax641446.QuadraticLines.Line f x h) ∧
    ∀ j e, (D.ordinary j).check e (fun i => f ((D.ordinary j).query e i))
  no : ¬Lax641446.GapReduction.Satisfiable F → FieldGap D Lax641446.FormulaTests.tolerance

end Lax641446.ScoreTestParameters
end

-- Lax641446.FormulaSchedule
section
namespace Lax641446.FormulaSchedule

open Lax641446.ScoreTestParameters Lax641446.ScoreFunding Lax641446.FundedHistory

noncomputable section

def T (q : ℕ) : ℝ := 100*q

def degree (q : ℕ) := 2048*(100*q)^2

def capture (q : ℕ) : ℝ := (1/4)^(degree q+2)

def firstSignal (q : ℕ) := capture q/4

def error (q : ℕ) := capture q/160000

def clip (q : ℕ) := 1+3200*(T q+1)/capture q

def moment (q : ℕ) := 32*(T q+2)

def gamma (q : ℕ) := firstSignal q/(16*moment q)

def intensity (q : ℕ) := firstSignal q/(128*clip q^2)

def lower (q : ℕ) := intensity q/(8*(T q+1))

def upper (q : ℕ) := 16/gamma q

structure Calibration (q : ℕ) where
  common : Common
  delta : ℚ
  stages : ℕ
  delta_pos : 0 < delta
  stages_pos : 0 < stages
  width_signal : 80*delta/gamma q ≤ intensity q*common.hit/2
  width_error : (upper q*common.hit/common.error+1)*(80*common.modes*delta/gamma q) ≤ 2*lower q*common.hit*(T q+1)
  room : 32*clip q*moment q*(T q+3) ≤ stages*firstSignal q*delta

def Calibration.funding {q : ℕ} (A : Calibration q) (hq : 0 < q) : Parameters where
  T := T q
  stages := A.stages
  modes := A.common.modes
  degree := degree q
  p := A.common.hit
  least := A.common.least
  e := error q
  Δ := A.delta
  T_pos := by unfold T; positivity
  stages_pos := A.stages_pos
  modes_pos := A.common.modes_pos
  p_pos := A.common.hit_pos
  p_one := A.common.hit_one
  least_pos := A.common.least_pos
  e_pos := by unfold error capture; positivity
  delta_pos := by exact_mod_cast A.delta_pos

end

end Lax641446.FormulaSchedule
end

-- Lax641446.FormulaDemand
section
namespace Lax641446.FormulaDemand

open MeasureTheory Lax641446.ScoreKeys Lax641446.RoundedScores Lax641446.ScoreTestParameters

open Lax641446.FormulaSchedule Lax641446.FundedHistory Lax641446.PrimaryScoreLaw

open Lax641446.GapReduction Lax641446.NumericalExperiments

noncomputable section

structure Grid (b k : ℕ) (ss : List ℝ) where
  keys : ℕ
  two : 2 ≤ keys
  coding : Coding b keys
  fit : ss.length*k≤coding.arity
  room : radius ss≤coding.radius
  fine : coding.error<1/16
  key_count : keys ≤ (b+1)^coding.arity*(2*coding.radius*coding.mesh+1)^(2^coding.arity)

def scales {q : ℕ} {A : Calibration q} {hq : 0<q} (H : Plan (A.funding hq) A.common.queries) :=
  Lax641446.DemandSlots.scales (Lax641446.FrozenScoreExperiment.stages H.history)

variable {C : Common} {mix lo up bd : ℝ} {F : Formula}

def template (E : Presentation C mix lo up bd F) {ss : List ℝ} (G : Grid E.bits C.queries ss) :=
  Lax641446.DemandTemplate.template G.coding ss E.publicSeeds.positive E.publicSeeds.primary G.fit

def score (E : Presentation C mix lo up bd F) {ss : List ℝ} (G : Grid E.bits C.queries ss)
    (s : Fin (template E G).seeds) :=
  Lax641446.DemandTemplate.score ss E.publicSeeds.primary (Lax641446.DemandTemplate.decodeSeed E.publicSeeds.count ss.length s)

end

end Lax641446.FormulaDemand
end

-- Lax641446.ComparisonTemplates
section
namespace Lax641446.ComparisonTemplates

open MeasureTheory Lax641446.ScoreKeys Lax641446.RoundedScores Lax641446.NumericalExperiments

open Lax641446.FiniteWeights

open scoped Classical ENNReal

noncomputable section

structure Scheme (b a : ℕ) where
  seeds : ℕ
  patterns : ℕ
  dimension : ℕ
  weight : Fin seeds → ℚ
  positive : ∀ i, 0≤weight i
  normalized : ∑ i, weight i=1
  pattern : Fin seeds → Fin patterns
  names : Fin seeds → Bool → Names b a
  law : Fin patterns → Measure (Fin dimension → ℝ)
  finite : ∀ t, IsFiniteMeasure (law t)
  entry : Fin patterns → Bool → (Fin dimension → ℝ) → Cube a → ℝ
  measurable : ∀ t side row, Measurable (fun v => entry t side v row)

def Scheme.score {b a : ℕ} (U : Scheme b a) (side : Bool) (s : Fin U.seeds) (v : Fin U.dimension → ℝ) : Score b :=
  fun w => U.entry (U.pattern s) side v (restrictBits (U.names s side) w)

def Scheme.raw {b a : ℕ} (U : Scheme b a) (G : Score b → Score b → ℝ) :=
  ∑ s, (U.weight s:ℝ)*∫ v, G (U.score false s v) (U.score true s v) ∂U.law (U.pattern s)

abbrev Tables (a g : ℕ) := Bool → Cube a → Fin g

def index {b a g : ℕ} (names : Names b a) (t : Cube a → Fin g) : Key b a g :=
  ⟨evaluate (names,t),⟨(names,t),rfl⟩⟩

def template {b k : ℕ} (C : Coding b k) (U : Scheme b C.arity) : Template (k*k) where
  seeds := U.seeds
  patterns := U.patterns
  dimension := U.dimension
  slots := Fintype.card (Tables C.arity (2*C.radius*C.mesh+1))
  seed := U.weight
  nonnegative := U.positive
  normalized := U.normalized
  pattern := U.pattern
  law := U.law
  finite := U.finite
  outcome t v := Fintype.equivFin _ (fun side row => gridIndex C.radius C.mesh (U.entry t side v row) : Tables C.arity _)
  measurable t := (measurable_of_finite _).comp (measurable_pi_lambda _ (fun side => measurable_pi_lambda _ fun row =>
    (Lax641446.ScoreKeys.grid_measurable C.radius C.mesh).comp (U.measurable t side row)))
  key s j := let out := (Fintype.equivFin (Tables C.arity (2*C.radius*C.mesh+1))).symm j
             finProdFinEquiv (C.number (index (U.names s false) (out false)),C.number (index (U.names s true) (out true)))

end

end Lax641446.ComparisonTemplates
end

-- Lax641446.FormulaScores
section
namespace Lax641446.FormulaScores

open MeasureTheory Lax641446.RoundedScores Lax641446.ScoreTestParameters

open Lax641446.FormulaSchedule Lax641446.FundedHistory Lax641446.FormulaDemand

open Lax641446.GapReduction Lax641446.ComparisonTemplates

noncomputable section

variable {C : Common} {mix lo up bd : ℝ} {F : Formula} {ss : List ℝ}

structure Certificate (E : Presentation C mix lo up bd F) (G : Grid E.bits C.queries ss) (U : Scheme E.bits G.coding.arity) : Prop where
  norm : Lax641446.FiniteWeights.total (Lax641446.FormulaDemand.template E G).experiment.law=1
  seeds : ∀ s, (Lax641446.FormulaDemand.template E G).seed s = 1/(E.publicSeeds.count^ss.length:ℕ)
  demand_measurable : ∀ s, Measurable (Lax641446.FormulaDemand.score E G s)
  pair_measurable : ∀ side s, Measurable (U.score side s)
  demand_key : ∀ s v, G.coding.round (Lax641446.FormulaDemand.score E G s v) = (Lax641446.FormulaDemand.template E G).result s v
  pair_key : ∀ s v, finProdFinEquiv (G.coding.round (U.score false s v),G.coding.round (U.score true s v)) =
    (Lax641446.ComparisonTemplates.template G.coding U).result s v
  demand_local : ∀ s, ∀ᵐ v ∂(Lax641446.FormulaDemand.template E G).law ((Lax641446.FormulaDemand.template E G).pattern s),
    G.coding.Local (Lax641446.FormulaDemand.score E G s v)
  pair_local : ∀ s, ∀ᵐ v ∂U.law (U.pattern s), G.coding.Local (U.score false s v) ∧ G.coding.Local (U.score true s v)
  cost_integrable : ∀ s w, Integrable (fun v => |U.score false s v w-U.score true s v w|) (U.law (U.pattern s))

def source (E : Presentation C mix lo up bd F) (G : Grid E.bits C.queries ss) (U : Scheme E.bits G.coding.arity)
    (data : Certificate E G U) (budget : 2*G.coding.error*U.raw (fun _ _ => 1) ≤ 1) : Source where
  bits := E.bits
  keys := G.keys
  two := G.two
  coding := G.coding
  demand := Lax641446.FormulaDemand.template E G
  comparison := Lax641446.ComparisonTemplates.template G.coding U
  norm := data.norm
  seedScale := E.publicSeeds.count^ss.length
  positive := pow_pos E.publicSeeds.positive _
  seeds s _ := (data.seeds s).symm.le
  demandScore := Lax641446.FormulaDemand.score E G
  first := U.score false
  second := U.score true
  demand_measurable := data.demand_measurable
  first_measurable := data.pair_measurable false
  second_measurable := data.pair_measurable true
  demand_key s := Filter.Eventually.of_forall (data.demand_key s)
  pair_key s := Filter.Eventually.of_forall (data.pair_key s)
  fine := G.fine
  budget := budget
  demand_local := data.demand_local
  comparison_local := data.pair_local
  integrable_cost w s := data.cost_integrable s w

end

end Lax641446.FormulaScores
end

-- Lax641446.FormulaHistory
section
namespace Lax641446.FormulaHistory
end Lax641446.FormulaHistory
end

-- Lax641446.FormulaComparisons
section
namespace Lax641446.FormulaComparisons

open MeasureTheory Lax641446.ScoreFunding Lax641446.FundedHistory Lax641446.ScoreHistory Lax641446.ScoreTestParameters

open Lax641446.FormulaSchedule Lax641446.GapReduction Lax641446.RoundedScores Lax641446.FiniteWeights

open Lax641446.ExteriorSelection Lax641446.ComparisonTemplates Lax641446.FormulaDemand

noncomputable section

variable {q k : ℕ} {U : Parameters}

/-- One fixed schedule and its finite score source on every encoded formula. -/
structure Construction (q : ℕ) (hq : 0<q) (mix : ℝ) where
  calibration : Calibration q
  plan : Plan (calibration.funding hq) calibration.common.queries
  tests : ∀ F, Presentation calibration.common mix (lower q) (upper q) (clip q) F
  grid : ∀ F, Grid (tests F).bits calibration.common.queries (scales plan)
  scheme : ∀ F, Scheme (tests F).bits (grid F).coding.arity
  checked : ∀ F, Lax641446.FormulaScores.Certificate (tests F) (grid F) (scheme F)
  fine : ∀ F, 2*(grid F).coding.error*(scheme F).raw (fun _ _ => 1)≤1

def Construction.source {hq : 0<q} {mix : ℝ} (Z : Construction q hq mix) (F : Formula) :=
  Lax641446.FormulaScores.source (Z.tests F) (Z.grid F) (Z.scheme F) (Z.checked F) (Z.fine F)

end

end Lax641446.FormulaComparisons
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

-- Lax641446.PrimaryHistories
section
namespace Lax641446.PrimaryHistories
end Lax641446.PrimaryHistories
end

-- Lax641446.FormulaSoundness
section
namespace Lax641446.FormulaSoundness

open MeasureTheory Lax641446.RoundedScores Lax641446.FormulaComparisons Lax641446.ScoreFunding

open Lax641446.PrimaryHistories Lax641446.FormulaHistory Lax641446.FormulaSchedule Lax641446.GapReduction

open Lax641446.FiniteWeights

noncomputable section

variable {q : ℕ} {hq : 0<q} {mix : ℝ}

axiom experiments (q : ℕ) (hq : 0<q) (mix : ℝ) (hm : 0<mix) :
    ∃ (Z : Construction q hq mix) (W : ℚ) (a R m : ℕ),
      (∀ F, (Z.grid F).coding.arity=a ∧ (Z.grid F).coding.radius=R ∧ (Z.grid F).coding.mesh=m) ∧
      (∀ F, (Z.source F).comparison.average (fun _ _ => 1)≤(W:ℝ)) ∧
      (∀ F, Satisfiable F → Lax641446.TruthSlots.Positive (Z.source F)) ∧
      (∀ F, ¬Satisfiable F → Lax641446.AnalyticSoundness.Negative (Z.source F) q)

end

end Lax641446.FormulaSoundness
end
