-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Field
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.CharP.Two
import Mathlib.Algebra.Order.BigOperators.Expect
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Algebra.Polynomial.Roots
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Max
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.List.OfFn
import Mathlib.Data.Real.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.FieldTheory.Finite.Basic
import Mathlib.FieldTheory.Finiteness
import Mathlib.LinearAlgebra.Dual.Lemmas
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.LinearAlgebra.Lagrange
import Mathlib.MeasureTheory.Constructions.Pi
import Mathlib.MeasureTheory.Function.Floor
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Integral.Bochner.SumMeasure
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.Probability.Moments.Variance
import Mathlib.Probability.ProbabilityMassFunction.Constructions
import Mathlib.Probability.ProbabilityMassFunction.Integrals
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

def sampled {α : Type} [Fintype α] {n : ℕ} (L : Fin n → Law α) : Law (Fin n → α) where
  weight a := ∏ i, (L i).weight (a i)
  nonnegative a := Finset.prod_nonneg fun i _ => (L i).nonnegative (a i)
  total := by rw [← Fintype.prod_sum]; simp only [Law.total,Finset.prod_const_one]

end

end Lax641446.PrefixLaws
end

-- Lax641446.ScoreFreezing
section
namespace Lax641446.ScoreFreezing

open Lax641446.ExteriorSelection Lax641446.EntropyRounding

noncomputable section

abbrev Half (h : ℕ) := ↥((Finset.univ : Finset (Fin (2*h))).powersetCard h)

def half (h : ℕ) : Law (Half h) where
  weight _ := 1/(((2*h).choose h : ℕ):ℝ)
  nonnegative _ := by positivity
  total := by
    have pos : 0 < ((2*h).choose h:ℝ) := by exact_mod_cast Nat.choose_pos (show h ≤ 2*h by omega)
    simp [Half, pos.ne']

def freezeLaw {M : ℕ} (h : Fin M → ℕ) : Law ((j : Fin M) → Half (h j)) where
  weight u := ∏ j, (half (h j)).weight (u j)
  nonnegative u := Finset.prod_nonneg fun j _ => (half _).nonnegative _
  total := by rw [←Fintype.prod_sum]; simp only [Law.total, Finset.prod_const_one]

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

open MeasureTheory Lax641446.ScoreMarginals Lax641446.ExteriorSelection Lax641446.PrefixLaws Lax641446.EntropyRounding

noncomputable section

def coin (ρ : ℝ) (h0 : 0 ≤ ρ) (h1 : ρ ≤ 1) : Law Bool where
  weight b := if b then 1-ρ else ρ
  nonnegative b := by cases b <;> simp [h0,h1]
  total := by simp

def maskLaw (n : ℕ) (ρ : ℝ) (h0 : 0 ≤ ρ) (h1 : ρ ≤ 1) := sampled (fun _ : Fin n => coin ρ h0 h1)

variable {ι : Type} [Fintype ι] [DecidableEq ι] {X : ι → Type} [∀ i, MeasurableSpace (X i)]

variable (μ : (i : ι) → Measure (X i)) {n : ℕ}

def retained (slot : ι → Fin n) (m : Fin n → Bool) : Finset ι := Finset.univ.filter (fun i => m (slot i))

def noise (slot : ι → Fin n) (ρ : ℝ) (h0 : 0 ≤ ρ) (h1 : ρ ≤ 1) (f : ((i : ι) → X i) → ℝ) :=
  mean (maskLaw n ρ h0 h1) (fun m => ∫ x, ∫ y, (f x-f (splice (retained slot m) x y))^2 ∂Measure.pi μ ∂Measure.pi μ)

end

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

def slotNumber (h : Fin M → ℕ) (c : Coord h) := Fintype.equivFin (Slot h) c.1

variable {X : Coord h → Type} [∀ i, MeasurableSpace (X i)] (μ : (i : Coord h) → Measure (X i))

end

end Lax641446.ScoreCapture
end

-- Lax641446.DemandSlots
section
namespace Lax641446.DemandSlots
end Lax641446.DemandSlots
end

-- Lax641446.TagDichotomy
section
namespace Lax641446.TagDichotomy
end Lax641446.TagDichotomy
end

-- Lax641446.FourCalibration
section
namespace Lax641446.FourCalibration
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

def update {b : ℕ} (s : ℝ) (x : (Predicate b × ℝ) × Score b) : Score b :=
  fun w => x.2 w + s*x.1.2*indicator (x.1.1 w)

def demand {b : ℕ} (P : Law (Predicate b)) : List ℝ → Measure (Score b)
  | [] => Measure.dirac 0
  | s :: ss => (((pmf P).toMeasure.prod amplitude).prod (demand P ss)).map (update s)

end

end Lax641446.PrimaryScoreLaw
end

-- Lax641446.PrimaryScoreCoordinates
section
namespace Lax641446.PrimaryScoreCoordinates

open MeasureTheory Lax641446.ExteriorSelection Lax641446.RoundedScores Lax641446.FiniteWeights

open Lax641446.PrimaryScoreLaw Lax641446.ScoreCapture Lax641446.ScoreMarginals Lax641446.ScoreNoiseSpectrum

noncomputable section

abbrev Value (b : ℕ) : Bool → Type
  | false => Predicate b
  | true => ℝ

variable {b M : ℕ} {h : Fin M → ℕ}

abbrev Sample (b : ℕ) (h : Fin M → ℕ) := (c : Coord h) → Value b c.2

def addSlots (ss : List ℝ) (r : Fin ss.length → Predicate b) (a : Fin ss.length → ℝ) (B : Score b) : Score b :=
  fun w => B w + ∑ j, ss.get j*a j*indicator (r j w)

def score (ss : List ℝ) (e : Slot h ≃ Fin ss.length) (v : Sample b h) :=
  addSlots ss (fun j => v (e.symm j,false)) (fun j => v (e.symm j,true)) 0

end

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

def localEnergy (F : Finset (Slot h)) (f : ((c : Coord h) → X c) → ℝ) (x : (c : Coord h) → X c) :=
  ∑ i : Slot h, reveal μ (background F) (fun y => (basic μ F i f y)^2) x

end

end Lax641446.ScoreAmplitudeBounds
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

def applyEach (q : (i : ι) → X i → Y i) (x : (i : ι) → X i) (i : ι) := q i (x i)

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

def read (r : A → Predicate b) (c : Coord h) : Input A c.2 → Value b c.2 :=
  match c with
  | (_, false) => r
  | (_, true) => id

axiom labelled {A : Type} [Fintype A] [MeasurableSpace A] [MeasurableSingletonClass A] {b M : ℕ}
    {h : Fin M → ℕ} (P : Law A) (r : A → Predicate b) (ss : List ℝ) (e : Slot h ≃ Fin ss.length)
    (H : Score b → Bool) (mH : Measurable H) (k : ℕ) (room : ∀ j, 2*k ≤ h j)
    (ρ : ℝ) (h0 : 0 ≤ ρ) (h1 : ρ ≤ 1) (large : 1 ≤ k*ρ) :
    let μ := raw (h := h) P
    let f := fun x => indicator (H (score ss e (applyEach (read r) x)))
    let m := ∫ Y, indicator (H Y) ∂demand (mapLaw P r) ss
    let ν := m*(1-m)
    noise μ (slotNumber h) ρ h0 h1 f ≤ ν/16 →
      (mean (freezeLaw h) (fun u => ∫ x, localEnergy μ (frozen u) f x ∂Measure.pi μ) ≤ ν) ∧
      (∀ F x, localEnergy μ F f x ≤ 1/4) ∧
      (1/4:ℝ)^(k+2)*ν ≤ mean (freezeLaw h) (fun u => ∑ i : Slot h,
        ∫ x, (reveal μ (both (frozen u) i) (basic μ (frozen u) i f) x)^2 ∂Measure.pi μ)

end

end Lax641446.PrimaryPresentations
end
