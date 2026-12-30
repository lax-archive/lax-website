-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.Order.BigOperators.Expect
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Max
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.List.OfFn
import Mathlib.Data.Real.Basic
import Mathlib.MeasureTheory.Function.Floor
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Integral.Bochner.SumMeasure
import Mathlib.Tactic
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

abbrev Response (b : ℕ) := Predicate b → Bool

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

def productMass {t b : ℕ} (w : Fin t → Predicate b → ℝ) (W : Response b) : ℝ :=
  ∑ r : Fin t → Predicate b, (∏ i, w i (r i)) * indicator (W (conjunction r))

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

def iid (W : Response b) := productMass (t:=M.context+1) (fun _ => M.system.mixture) W

def expected (s : Fin (M.context+1) → Fin M.system.types) := ∏ i, M.system.target (s i)

def pattern (s : Fin (M.context+1) → Fin M.system.types) (W : Response b) :=
  productMass (fun i => (M.system.law (s i)).weight) W

def violation (j : Fin M.system.orders) (s : Fin M.context → Fin M.system.types) (W : Response b) : ℝ :=
  ∑ v : Predicate b × Predicate b, (M.system.pair j).weight v *
    ∑ r : Fin M.context → Predicate b, (∏ i, (M.system.law (s i)).weight (r i)) *
      indicator (W (conjunction (Fin.cons v.1 r)) && !(W (conjunction (Fin.cons v.2 r))))

end Tests

/-- The estimates after the uniform threshold is drawn. The random point contains
the exterior and its threshold. The error bounds hold simultaneously for all laws. -/
structure Exterior {b : ℕ} (M : Tests b) (T ν : ℝ) (Ω : Type) [MeasurableSpace Ω] where
  law : Measure Ω
  probability : IsProbabilityMeasure law
  v : Ω → ℝ
  error : Ω → ℝ
  W : Ω → Response b
  v_nonneg : ∀ x, 0 ≤ v x
  error_nonneg : ∀ x, 0 ≤ error x
  v_integrable : Integrable v law
  error_integrable : Integrable error law
  lowerSignal : Ω → ℝ
  signal_le : ∀ x, lowerSignal x ≤ if v x ≤ M.bound then M.iid (W x) else 0
  signal_integrable : Integrable lowerSignal law
  v_mean : (∫ x, v x ∂law) ≤ (T+1)*ν
  signal : 4*M.lower*M.p*((T+1)*ν) ≤ ∫ x, lowerSignal x ∂law
  error_mean : (M.upper*M.p/M.error+1)*(∫ x, error x ∂law) ≤ 2*M.lower*M.p*((T+1)*ν)
  iid_upper : ∀ x, M.iid (W x) ≤ M.upper*M.p*v x + error x
  pattern_upper : ∀ x s, M.pattern s (W x) ≤ M.upper*M.expected s*v x + error x
  order_upper : ∀ x j s, M.violation j s (W x) ≤ error x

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

axiom threshold {b : ℕ} (M : Tests b) (T ν : ℝ) (hν : 0 < ν)
    {Ω : Type} [MeasurableSpace Ω] (D : Data M T ν Ω) : Nonempty (Exterior M T ν Ω)

end

end Lax641446.WidthThreshold
end
