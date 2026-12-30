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
import Mathlib.Analysis.Calculus.ContDiff.Convolution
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
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.MeasureTheory.Integral.Pi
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

-- Lax641446.PrimitiveFamily
section
namespace Lax641446.PrimitiveFamily
end Lax641446.PrimitiveFamily
end

-- Lax641446.ScoreSmoothing
section
namespace Lax641446.ScoreSmoothing

open MeasureTheory Set

noncomputable section

def density (ξ x : ℝ) := 15/(16*ξ)*(max (1-x^2/ξ^2) 0)^2

def densitySlope (ξ x : ℝ) := -(15/(4*ξ^3))*x*max (1-x^2/ξ^2) 0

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

def raw {n : ℕ} (ξ : ℝ) (i : Fin (n+1)) (u : Vec (n+1)) (F : Vec (n+1) → ℝ) :=
  ∫ a in 0..ξ, -densitySlope ξ a * ∫ y : Vec n,
    |F (u+i.insertNth a y)-F (u+i.insertNth (-a) y)| ∂law n ξ

end

end Lax641446.CellSmoothing
end

-- Lax641446.PrimaryScoreLaw
section
namespace Lax641446.PrimaryScoreLaw
end Lax641446.PrimaryScoreLaw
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

end

end Lax641446.WidthThreshold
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

def modes (M : Tests b) := Fintype.card (Vertical M)+2*Fintype.card (Ordered M)+2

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

def blank (b k : ℕ) : Program b k := ⟨fun _ => none,fun _ => false⟩

structure Record (b k : ℕ) where
  primary : Program b k
  fresh : Option (Program b k × Program b k)

def entry {b k : ℕ} (x : Record b k) : Fin 3 → Program b k :=
  ![x.primary,x.fresh.elim (blank b k) Prod.fst,x.fresh.elim (blank b k) Prod.snd]

def number (k : ℕ) : Cube k ≃ Fin (2^k) :=
  (Fintype.equivFin _).trans (finCongr (by simp [Cube]))

def cell {b k : ℕ} (names : Names b k) (w : Assignment b) := number k (restrictBits names w)

def address {s k : ℕ} (i : Fin s) (t : Fin 3) (q : Fin k) : Fin (s*(3*k)) :=
  finProdFinEquiv (i,finProdFinEquiv (t,q))

def refine {b a k s : ℕ} (old : Names b a) (x : Fin s → Record b k) : Names b (a+s*(3*k)) :=
  Fin.addCases old fun j =>
    let io := finProdFinEquiv.symm j
    let tq := finProdFinEquiv.symm io.2
    (entry (x io.1) tq.1).names tq.2

def answers {a s k : ℕ} (z : Fin (2^(a+s*(3*k)))) (i : Fin s) (t : Fin 3) : Cube k :=
  fun q => (number _).symm z (Fin.natAdd a (address i t q))

end

end Lax641446.ScoreCells
end

-- Lax641446.PrimitivePrograms
section
namespace Lax641446.PrimitivePrograms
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

instance (b k : ℕ) : MeasurableSpace (Program b k) := ⊤

abbrev Fresh (b k : ℕ) := (Program b k × Program b k) × ℝ × ℝ

abbrev Sample (M : Tests b) (k J : ℕ) := (Program b k × ℝ) × Option (Tag M J) × Fresh b k

def questions {M : Tests b} {J : ℕ} (x : Sample M k J) : Record b k :=
  ⟨x.1.1,x.2.1.map (fun _ => x.2.2.1)⟩

end

end Lax641446.PresentedTrials
end

-- Lax641446.ScoreMarking
section
namespace Lax641446.ScoreMarking

open MeasureTheory Lax641446.FiniteWeights Set

noncomputable section

def count {n : ℕ} {Ω : Fin n → Type} (hit : (i : Fin n) → Ω i → Bool) (x : (i : Fin n) → Ω i) : ℝ :=
  ∑ i, indicator (hit i (x i))

end

end Lax641446.ScoreMarking
end

-- Lax641446.MarkedTrials
section
namespace Lax641446.MarkedTrials

open MeasureTheory Lax641446.PresentedTrials Lax641446.ScorePathMenu Lax641446.ExteriorSelection

open Lax641446.WidthThreshold Lax641446.FiniteWeights Lax641446.RoundedScores

open Lax641446.EntropyRounding Lax641446.PrimitiveFamily Lax641446.ScoreMarking

open scoped Classical

noncomputable section

variable {b k J : ℕ} {M : Tests b}

def beta (M : Tests b) (J : ℕ) (α : ℝ) := α/(2*modes M*2^J)

def tagMatch (m : Mode M) (d : Fin J → Bool) (z : Sample M k J) := decide (z.2.1=some (m,d,true))

def verticalHit (v : Vertical M) (d : Fin J → Bool) (w : Assignment b) (z : Sample M k J) :=
  tagMatch (.inl v) d z && z.2.2.1.1.eval w

def sharedHit (w : Assignment b) (z : Sample M k J) := z.2.1.isNone && z.1.1.eval w

abbrev Family (M : Tests b) (J : ℕ) := Mode M × (Fin J → Bool)

def event {n : ℕ} {Y : Type} (hit : Y → Bool) (a : ℝ) : Set (Fin n → Y) :=
  {x | 2*n*a < count (fun _ => hit) x}

def front {Y : Type} (n r : ℕ) (x : Fin (n+r) → Y) (i : Fin n) := x (Fin.castAdd r i)

def marked (M : Tests b) (k J n r : ℕ) (α : ℝ) (w : Assignment b) : Set (Fin (n+r) → Sample M k J) :=
  (⋃ a : Family M J, front n r ⁻¹' event (tagMatch a.1 a.2) (beta M J α)) ∪
  (⋃ a : Family M J, match a.1 with
    | .inl v => front n r ⁻¹' event (verticalHit v a.2 w) (beta M J α*target M v)
    | .inr _ => ∅) ∪ event (sharedHit w) M.p

open Lax641446.ScoreCells Lax641446.ScoreKeys

/-- On a formal label the hit tests read the stored answer blocks. -/
def cellMarked {l : ℕ} (M : Tests b) (k n r : ℕ) (α : ℝ)
    (x : Fin (n+r) → Sample M k (2^l)) (z : Fin (2^(l+(n+r)*(3*k)))) : Prop :=
  (∃ a : Family M (2^l), front n r x ∈ event (tagMatch a.1 a.2) (beta M (2^l) α)) ∨
  (∃ (v : Vertical M) (d : Fin (2^l) → Bool), 2*n*(beta M (2^l) α*target M v) <
    ∑ j : Fin n, let i := j.castAdd r
                 indicator (tagMatch (.inl v) d (x i) && (x i).2.2.1.1.test (answers z i 1))) ∨
    2*(n+r:ℕ)*M.p < ∑ i, indicator ((x i).2.1.isNone && (x i).1.1.test (answers z i 0))

def marks {l : ℕ} (M : Tests b) (k n r : ℕ) (α : ℝ) (old : Names b l)
    (x : Fin (n+r) → Sample M k (2^l)) : Finset (Fin (2^(l+(n+r)*(3*k)))) :=
  Finset.univ.filter fun z => (∃ w, cell (refine old (fun i => questions (x i))) w = z) ∧
    cellMarked M k n r α x z

open Lax641446.CellSmoothing

/-- The raw comparison for the marked coordinates of any finite partition. -/
def markedRaw (ξ : ℝ) : {n : ℕ} → Finset (Fin n) → Vec n → (Vec n → ℝ) → ℝ
  | 0, _, _, _ => 0
  | _+1, A, u, F => ∑ i ∈ A, raw ξ i u F

axiom raw_witness {l : ℕ} (M : Tests b) (k n r : ℕ) (α ξ : ℝ) (pos : 0 < ξ) (old : Names b l)
    (w : Assignment b) (μ : Measure (Fin (n+r) → Sample M k (2^l)))
    (base : (Fin (n+r) → Sample M k (2^l)) → ℝ)
    (shift : (Fin (n+r) → Sample M k (2^l)) → Vec (2^(l+(n+r)*(3*k)))) :
    (∫ x, markedRaw ξ (marks M k n r α old x) (shift x)
      (fun v => base x+v (cell (refine old (fun i => questions (x i))) w)) ∂μ) =
        μ.real (marked M k (2^l) n r α w)

end

end Lax641446.MarkedTrials
end
