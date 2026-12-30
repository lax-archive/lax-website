-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Log.NegMulLog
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

def accepts (v : ℝ) (W : Response b) : Prop :=
  0 < v ∧ v ≤ M.bound ∧ M.lower*v*M.p ≤ M.iid W ∧
  (∀ s, M.pattern s W ≤ v*(M.upper*M.expected s+M.error)) ∧
  ∀ j s, M.violation j s W ≤ M.error*v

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

def defect (A y : ℝ) := y*Real.log (A/y)

structure Profile {b : ℕ} (S : Primitive b) (ζ : ℝ) where
  prefixes : ℕ
  prefixLaw : Law (Fin prefixes)
  A : ℝ
  positive : 0 < A
  density : Fin prefixes → Predicate b → ℝ
  clipped : Fin prefixes → Predicate b → ℝ
  range : ∀ d r, 0 ≤ clipped d r ∧ clipped d r ≤ density d r ∧ clipped d r ≤ A
  loss : ℝ
  entropy : ℝ
  rate : ℝ
  order : ℝ
  clipping_loss : mean prefixLaw (fun d => mean S.mix (fun s => mean (S.law s)
    (fun r => density d r-clipped d r))) ≤ loss
  entropy_defect : mean prefixLaw (fun d => mean S.mix (fun s => mean (S.law s)
    (fun r => defect A (clipped d r)))) ≤ entropy
  types : ∀ s, mean prefixLaw (fun d => |S.mix.weight s*mean (S.law s) (density d)-S.mix.weight s*A*S.target s|) ≤ rate
  comparisons : ∀ j, mean prefixLaw (fun d => mean (S.pair j)
    (fun v => max (density d v.1-density d v.2) 0)) ≤ order
  small : (∑ s, (loss+2*entropy+rate)/(A*S.mix.weight s)) +
    (∑ j, ((loss+2*entropy)/S.mix.weight (S.left j) +
      (loss+2*entropy)/S.mix.weight (S.right j)+order)/A) < ζ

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

def meet {b : ℕ} (a r : Predicate b) : Predicate b := fun x => a x && r x

def unitPred {b : ℕ} : Predicate b := fun _ => true

/-- Expectation after appending independent predicates to the fixed prefix $a$. -/
def iterate {b : ℕ} (P : Law (Predicate b)) : ℕ → (Predicate b → ℝ) → Predicate b → ℝ
  | 0, f, a => f a
  | n+1, f, a => mean P (fun r => iterate P n f (meet a r))

def productLaw {b : ℕ} (P : Law (Predicate b)) (n : ℕ) :=
  mapLaw (sampled (fun _ : Fin n => P)) conjunction

def success {b : ℕ} (P : Law (Predicate b)) (W : Response b) (n : ℕ) :=
  iterate P n (fun r => indicator (W r))

theorem success_nonnegative {b : ℕ} (P : Law (Predicate b)) (W : Response b) (n : ℕ) (a : Predicate b) :
    0 ≤ success P W n a := by
  induction n generalizing a with
  | zero => cases h : W a <;> simp [success,iterate,indicator,h]
  | succ n ih => exact Finset.sum_nonneg fun r _ => mul_nonneg (P.nonnegative r) (ih (meet a r))

def posterior {α : Type} [Fintype α] (P : Law α) (z : α → ℝ) (nz : ∀ a, 0 ≤ z a)
    (positive : 0 < mean P z) : Law α where
  weight a := P.weight a*z a / mean P z
  nonnegative a := div_nonneg (mul_nonneg (P.nonnegative a) (nz a)) positive.le
  total := by rw [← Finset.sum_div]; exact div_self positive.ne'

/-- Use a zero density on zero-likelihood prefixes, which have zero posterior mass. -/
def density {b : ℕ} (P : Law (Predicate b)) (W : Response b) (m : ℕ) (a r : Predicate b) :=
  success P W m (meet a r) / success P W (m+1) a

def normalizer {b : ℕ} (P : Law (Predicate b)) (W : Response b) (j m : ℕ) :=
  mean (productLaw P j) (success P W (m+1))

def conditioned {b : ℕ} (P : Law (Predicate b)) (W : Response b) (j m : ℕ)
    (positive : 0 < normalizer P W j m) :=
  posterior (productLaw P j) (success P W (m+1)) (success_nonnegative P W (m+1)) positive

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

-- Lax641446.EntropyClipping
section
namespace Lax641446.EntropyClipping

open Lax641446.ExteriorSelection Lax641446.PrefixLaws Lax641446.ConditionalComparisons

open Lax641446.EntropyRounding

noncomputable section

def phi (x : ℝ) := x*Real.log x

def stepLoss (u rate weight : ℝ) := u+rate/weight

def entropyLoss (shortfall beta lowerZ u cap rate weight : ℝ) :=
  shortfall + beta*(Real.log (1/beta)+2)/lowerZ +
    (1+Real.log (1/beta))*u+(1+Real.log cap)*(rate/weight)

/-- Quantities chosen from the numerical type and comparison data, before drawing a prefix. -/
structure Window {b : ℕ} (M : Tests b) where
  anchor : Anchor M.system
  j : ℕ
  m : ℕ
  length : j+m = M.context
  honest_le : M.system.honest ≤ 1
  beta : ℝ
  beta_pos : 0 < beta
  beta_le : beta ≤ 1
  lowerZ : ℝ
  lowerZ_pos : 0 < lowerZ
  shortfall : ℝ
  rate : ℝ
  small :
    let A := 1/M.system.honest
    let w := M.system.mix.weight anchor.top
    let u := M.error/(M.lower*M.p)
    let loss := stepLoss u rate w
    let entropy := entropyLoss shortfall beta lowerZ u (1/w) rate w
    (∑ s, (loss+2*entropy+rate)/(A*M.system.mix.weight s)) +
      (∑ k, ((loss+2*entropy)/M.system.mix.weight (M.system.left k) +
        (loss+2*entropy)/M.system.mix.weight (M.system.right k)+u)/A) < M.tolerance

/-- Three estimates preceding clipping in the proof of the rare-event criterion. -/
structure Rates {b : ℕ} (M : Tests b) (D : Window M) (W : Response b) : Prop where
  normalizes : D.lowerZ ≤ normalizer (mixture M.system) W D.j D.m
  entropy :
    let P := mixture M.system
    let f := density P W D.m
    mean (conditioned P W D.j D.m (D.lowerZ_pos.trans_le normalizes))
      (fun a => mean P (fun r => phi (f a r))) ≥ Real.log (1/M.system.honest)-D.shortfall
  types : ∀ s,
    let P := mixture M.system
    let f := density P W D.m
    mean (conditioned P W D.j D.m (D.lowerZ_pos.trans_le normalizes))
      (fun a => |M.system.mix.weight s * mean (M.system.law s) (f a) -
        M.system.mix.weight s * (1/M.system.honest) * M.system.target s|) ≤ D.rate

axiom profile {b : ℕ} (M : Tests b) (D : Window M) (v : ℝ) (W : Response b)
    (accepts : M.accepts v W) (rates : Rates M D W) : Nonempty (Profile M.system M.tolerance)

end

end Lax641446.EntropyClipping
end
