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

def mass (w : ι → ℝ) (h : ι → Bool) : ℝ := ∑ i, w i * indicator (h i)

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

def honest : ℝ := ∑ i, S.mix.weight i*S.target i

def calibrated (ζ : ℝ) (H : Response b) : Prop :=
  (∀ i, |mass (S.law i).weight H-S.target i| < ζ) ∧
  ∀ j, (∑ v, (S.pair j).weight v * indicator (H v.1 && !(H v.2))) < ζ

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

end

end Lax641446.PrefixLaws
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

/-- Sampling identities of the primitive experiment, including its comparison endpoints. -/
structure Laws {b q : ℕ} (S : Primitive b) (D : Four q) (L : Fin q → Bool → Predicate b) where
  nonempty : 0 < q
  literalType : Fin S.types
  literalTarget : S.target literalType = 1/2
  literalLaw : S.law literalType = mapLaw
    (joint (uniform (Fin q) ⟨⟨0,nonempty⟩⟩) (uniform Bool inferInstance)) (fun x => L x.1 x.2)
  eventType : Bool → Fin S.types
  eventTarget : ∀ sg, S.target (eventType sg) = if sg then 1/8 else 7/8
  eventLaw : ∀ sg, S.law (eventType sg) = mapLaw (draw D) (event D L sg)
  via : Bool → Fin 4 → Fin S.orders
  pairLaw : ∀ sg i, S.pair (via sg i) = mapLaw (draw D) (endpoints D L sg i)

/-- Uniform question marginals and the variance bound for every question-pair marginal. -/
structure Mixing {q : ℕ} (D : Four q) (μ : ℝ) : Prop where
  nonnegative : 0 ≤ μ
  uniform : ∀ i (f : Fin q → ℝ), mean D.law (fun e => f (D.query e i)) = 𝔼 a, f a
  pairs : ∀ i j, i ≠ j → ∀ f : Fin q → ℝ,
    |mean D.law (fun e => f (D.query e i)*f (D.query e j))-(𝔼 a, f a)^2|
      ≤ μ*((𝔼 a, (f a)^2)-(𝔼 a, f a)^2)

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

structure Laws {b q : ℕ} (S : Primitive b) (L : Fin q → Bool → Predicate b)
    (Y : Fin q → Fin q → Bool → Predicate b) where
  nonempty : 0 < q
  eventType : Bool → Fin S.types
  eventTarget : ∀ sg, S.target (eventType sg) = if sg then 1/4 else 3/4
  eventLaw : ∀ sg, S.law (eventType sg) = mapLaw (draws q nonempty) (hit L Y sg)
  via : Bool → Fin 3 → Fin S.orders
  pairLaw : ∀ sg i, S.pair (via sg i) = mapLaw (draws q nonempty) (comparison L Y sg i)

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

def Exchangeable {q : ℕ} (D : Four q) : Prop := ∀ g : (Fin 4 → Fin q) → ℝ,
  mean D.law (fun e => g (fun i => D.query e (Equiv.swap 0 1 i))) = mean D.law (fun e => g (D.query e))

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

def fraction {b : ℕ} (f : Fin b → Bool) : ℝ := (∑ q, indicator (f q))/b

def sumLiteral {b : ℕ} (i j : Fin b) (a : Bool) : Predicate b := fun y => decide ((y i ^^ y j) = a)

def nontags (mix ζ : ℝ) := 7*mix+208*ζ

def classBound (mix ζ : ℝ) := 2*(3*nontags mix ζ+6*ζ)

/-- Primitive match and comparison samplers, with the mixing and exchangeability
properties of the underlying bit questions. -/
structure TagTests {b : ℕ} (S : Primitive b) (ζ : ℝ) where
  bits_pos : 0 < b
  mixing : ℝ
  mixing_small : mixing ≤ 1/10^6
  tolerance_pos : 0 ≤ ζ
  tolerance_small : ζ ≤ 1/10^8
  four : TagDichotomy.Four b
  laws : FourCalibration.Laws S four literal
  pairMixing : FourCalibration.Mixing four mixing
  triple : TripleCalibration.Laws S literal sumLiteral
  sumLaws : FourCalibration.Laws S (SumRectangles.cross four) (SumRectangles.sums sumLiteral)
  sumMixing : FourCalibration.Mixing (SumRectangles.cross four) mixing
  exchangeable : SumRectangles.Exchangeable four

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

def joint (f : Fin T.seeds → (Fin T.arity → Bool) → ℝ) : ℝ :=
  ∑ e, T.law.weight e*((∑ a, f e a)/(2:ℝ)^T.arity)

def accept (y : Assignment b) := ∑ e, T.law.weight e*indicator (T.passes e (T.answers y e))

def orderError (H : Response b) (i : Fin T.arity) : ℝ :=
  T.joint (fun e a => indicator (H (T.event e a) && !(H (literal (T.query e i) (a i)))))

def queryMass (i : Fin T.arity) (f : Fin b → Bool) : ℝ :=
  ∑ e, T.law.weight e * indicator (f (T.query e i))

end Test

/-- Indices of the ordinary tests in the primitive family, their true sampling laws,
the soundness gap on bit assignments, and the bound on the fraction of base tags. -/
structure Checks {b : ℕ} (S : Primitive b) (ζ : ℝ) where
  count : ℕ
  test : Fin count → Test b
  B : ℝ
  nonnegative : 0 ≤ B
  eta : ℝ
  zeroType : Fin S.types
  zeroTarget : S.target zeroType = 0
  zeroLaw : ∀ H : Response b, mass (S.law zeroType).weight H = indicator (H (fun _ => false))
  matchType : Fin count → Fin S.types
  matchTarget : ∀ j, S.target (matchType j) = 1/(2:ℝ)^(test j).arity
  matchLaw : ∀ j H, mass (S.law (matchType j)).weight H =
    (test j).joint (fun e a => indicator (H ((test j).event e a)))
  comparison : ∀ j, Fin (test j).arity → Fin S.orders
  comparisonLaw : ∀ j i (H : Response b), (test j).orderError H i =
    ∑ v, (S.pair (comparison j i)).weight v*indicator (H v.1 && !(H v.2))
  marginal : ∀ j i f, (test j).queryMass i f ≤ B*fraction f
  tagTests : TagTests S ζ
  slack : ∀ j, (2:ℝ)^(test j).arity*(1+(test j).arity+416*(test j).arity*B)*ζ < eta
  rejects : ∀ y, ∃ j, eta ≤ 1-(test j).accept y

axiom obstruction {b : ℕ} (S : Primitive b) (ζ : ℝ) (tests : Checks S ζ) :
    ¬ ∃ H, S.calibrated ζ H

end

end Lax641446.OrdinaryDecoding
end
