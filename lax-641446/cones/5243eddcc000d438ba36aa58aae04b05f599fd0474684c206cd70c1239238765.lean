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
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Fin.VecNotation
import Mathlib.Data.Finset.Max
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.List.OfFn
import Mathlib.Data.Nat.Bitwise
import Mathlib.Data.Real.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.FieldTheory.Finite.Basic
import Mathlib.FieldTheory.Finiteness
import Mathlib.GroupTheory.Index
import Mathlib.LinearAlgebra.Basis.Defs
import Mathlib.LinearAlgebra.Dual.Lemmas
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.LinearAlgebra.Lagrange
import Mathlib.LinearAlgebra.Matrix.SchurComplement
import Mathlib.MeasureTheory.Function.Floor
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Integral.Bochner.SumMeasure
import Mathlib.Tactic
import Mathlib.Tactic.DeriveFintype
import Mathlib.Tactic.Positivity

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

-- Lax641446.FiniteCuts
section
namespace Lax641446.FiniteCuts
end Lax641446.FiniteCuts
end

-- Lax641446.GapReduction
section
namespace Lax641446.GapReduction

open Lax641446.FiniteCuts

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

end

end Lax641446.PrefixLaws
end

-- Lax641446.ConditionalComparisons
section
namespace Lax641446.ConditionalComparisons
end Lax641446.ConditionalComparisons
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

-- Lax641446.TripleCalibration
section
namespace Lax641446.TripleCalibration
end Lax641446.TripleCalibration
end

-- Lax641446.SumRectangles
section
namespace Lax641446.SumRectangles
end Lax641446.SumRectangles
end

-- Lax641446.OrdinaryDecoding
section
namespace Lax641446.OrdinaryDecoding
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

end

end Lax641446.PrimitiveFamily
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

def walk (times : Nonempty (Times K)) (bit : K →+ ZMod 2) (nb : ∃ a, bit a≠0) :
    Model (position C times) μ where
  d := d
  n := Fintype.card Groups
  m := C.m
  nonempty := C.nonempty
  u := C.u
  label := layout C
  directions := rfl
  pencilRate := C.rate
  evaluation := C.evaluation
  rows := C.rows
  standard := C.standard
  norm := C.norm
  spatial := C.spatial
  mask := C.mask
  bit := bit
  nontrivial_bit := nb

end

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

def Marginals :=
  let p := positions F C times label
  let k : Fin (width F) := ⟨0,Nat.zero_lt_succ _⟩
  ∀ t : Kind K, Lax641446.FieldQuestions.Uniform p
    (questions p C.u C.standard k (Equiv.refl _) F (address F) t)

def system (mixing : μ≤1/10^6) (bit : K →+ ZMod 2) (nb : ∃ a, bit a≠0)
    (marginals : Marginals F C times label) :
    BitSystem (bits C) :=
  let p := positions F C times label
  let k : Fin (width F) := ⟨0,Nat.zero_lt_succ _⟩
  let ix := Fintype.equivFin (Kind K)
  { bits_pos := Fintype.card_pos
    questions := p
    mixing := μ
    small := mixing
    walk := {walk C times bit nb with directions := rfl}
    extras := Fintype.card (Kind K)
    ordinary := fun j => questions p C.u C.standard k (Equiv.refl _) F (address F) (ix.symm j)
    uniform := fun j => marginals (ix.symm j) }

axiom correct (mixing : μ≤1/10^6) (large : 128≤Fintype.card Kˣ)
    (bit : K →+ ZMod 2) (nb : ∃ a, bit a≠0) :
    ∃ h : Marginals F C times label,
    let D := system F C times label mixing bit nb h
    Lax641446.FiniteSeedLaws.Input D ∧
      (Satisfiable F → ∃ f : D.questions.space → D.questions.K,
        (∀ x h, 0<D.questions.directions.weight h → Line f x h) ∧
        ∀ j e, (D.ordinary j).check e (fun i => f ((D.ordinary j).query e i))) ∧
      (¬Satisfiable F → FieldGap D tolerance)

end

end Lax641446.NumberedTests
end
