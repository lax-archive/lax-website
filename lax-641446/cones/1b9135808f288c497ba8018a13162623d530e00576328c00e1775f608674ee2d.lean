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
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Log.NegMulLog
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Max
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.List.OfFn
import Mathlib.Data.Real.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.FieldTheory.Finite.Basic
import Mathlib.FieldTheory.Finiteness
import Mathlib.LinearAlgebra.Dual.Lemmas
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.LinearAlgebra.Lagrange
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

def indicator (b : Bool) : ℝ := if b then 1 else 0

def total (w : ι → ℝ) : ℝ := ∑ i, w i

def mass (w : ι → ℝ) (h : ι → Bool) : ℝ := ∑ i, w i * indicator (h i)

def variance (w : ι → ℝ) (h : ι → Bool) : ℝ := mass w h * (1 - mass w h)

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

def Experiment.denominator (X : Experiment keys) (precision : ℕ) : ℕ :=
  precision * (X.slots + 1)

def floorEntry (d : ℕ) (x : ℝ) : ℚ := (⌊(d : ℝ) * x⌋₊ : ℚ) / d

def Experiment.lower (X : Experiment keys) (precision : ℕ) : Fin keys → ℚ :=
  push X.seed (fun s j => floorEntry (X.denominator precision) (X.entry (X.pattern s) j)) X.key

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

/-- An undirected rational-capacity graph.  Zero capacities encode absent edges.
There are no input demand weights: all distinct pairs have demand one. -/
structure Graph where
  n : ℕ
  two_le : 2 ≤ n
  capacity : Fin n → Fin n → ℚ
  nonnegative : ∀ i j, 0 ≤ capacity i j
  symmetric : ∀ i j, capacity i j = capacity j i
  diagonal : ∀ i, capacity i i = 0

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

/-- Signed numerator and positive denominator, both in binary. -/
def encodeRat (q : ℚ) : BitString :=
  decide (q.num < 0) :: (encodeNat q.num.natAbs ++ encodeNat q.den)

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

def encodeGraph (G : Graph) : BitString :=
  encodeNat G.n ++ (List.finRange G.n).flatMap (fun i =>
    (List.finRange G.n).flatMap (fun j => encodeRat (G.capacity i j)))

/-- The rational threshold is additional to the graph. -/
structure Instance where
  graph : Graph
  threshold : ℚ
  threshold_pos : 0 < threshold

def encodeInstance (I : Instance) : BitString :=
  block (encodeGraph I.graph) ++ encodeRat I.threshold

/-- This records graph size, every numeric bit length, and total output length.
The polynomial is quantified *inside* the choice of the fixed factor. -/
def OutputBound (R : Formula → Instance) (p : Polynomial ℕ) : Prop :=
  ∀ F, let I := R F
    I.graph.n + I.graph.n ^ 2 ≤ p.eval (formulaSize F) ∧
    (∀ i j, (encodeRat (I.graph.capacity i j)).length ≤ p.eval (formulaSize F)) ∧
    (encodeRat I.threshold).length ≤ p.eval (formulaSize F) ∧
    (encodeInstance I).length ≤ p.eval (formulaSize F)

end Lax641446.GapReduction
end

-- Lax641446.Clusters
section
namespace Lax641446.Clusters

open Lax641446.FiniteCuts Lax641446.GapReduction

structure Core where
  graph : Graph
  rep : Fin graph.n → Fin graph.n
  fixed : ∀ v, rep (rep v) = rep v
  supported : ∀ u v, graph.capacity u v ≠ 0 → rep u = u ∧ rep v = v

def arc (K : Core) (u v : Fin K.graph.n) : ℚ := if u ≠ v ∧ K.rep u = v then 1 else 0

/-- Multiply all intercluster capacities by a fixed scale and attach a star in each part. -/
def attach (K : Core) (scale cost : ℚ) (hs : 0 ≤ scale) (hc : 0 ≤ cost) : Graph where
  n := K.graph.n
  two_le := K.graph.two_le
  capacity u v := scale * K.graph.capacity u v + cost * (arc K u v + arc K v u)
  nonnegative u v := by
    have ha (i j : Fin K.graph.n) : 0 ≤ arc K i j := by unfold arc; split <;> norm_num
    exact add_nonneg (mul_nonneg hs (K.graph.nonnegative u v)) (mul_nonneg hc (add_nonneg (ha u v) (ha v u)))
  symmetric u v := by rw [K.graph.symmetric u v, add_comm (arc K u v)]
  diagonal u := by simp [K.graph.diagonal, arc]

/-- Each unordered pair contributes one copy of its capacity. -/
def totalWeight (G : Graph) : ℚ := (∑ u, ∑ v, G.capacity u v) / 2

end Lax641446.Clusters
end

-- Lax641446.WeightNormalization
section
namespace Lax641446.WeightNormalization

open Lax641446.FiniteWeights

variable {ι : Type*} [Fintype ι]

noncomputable def normalized (l : ι → ℝ) : ι → ℝ := fun i => l i / total l

end Lax641446.WeightNormalization
end

-- Lax641446.WeightReplacement
section
namespace Lax641446.WeightReplacement

open Lax641446.FiniteWeights

variable {ι : Type*} [Fintype ι]

/-- The original law restricted to keys with zero retained demand. -/
noncomputable def auxiliaryWeights (w retained : ι → ℝ) : ι → ℝ := by
  classical
  exact fun i => if retained i = 0 then w i else 0

end Lax641446.WeightReplacement
end

-- Lax641446.WeightReplication
section
namespace Lax641446.WeightReplication

open Lax641446.FiniteWeights

open Lax641446.WeightReplacement

variable {ι : Type*} [Fintype ι]

noncomputable def copies (K : ℕ) (p : ℝ) : ℕ := if 0 < p then ⌈(K : ℝ) * p⌉₊ else 1

noncomputable def population (K : ℕ) (p : ι → ℝ) : ℕ := ∑ i, copies K (p i)

noncomputable def countingWeights (K : ℕ) (p : ι → ℝ) : ι → ℝ :=
  fun i => (copies K (p i) : ℝ) / population K p

end Lax641446.WeightReplication
end

-- Lax641446.ThresholdCuts
section
namespace Lax641446.ThresholdCuts

open Lax641446.FiniteCuts Lax641446.Clusters

open Lax641446.FiniteWeights Lax641446.WeightNormalization Lax641446.WeightReplication

open Lax641446.RationalTables

noncomputable section

open scoped Classical

def matrixTotal {n : ℕ} (w : Fin n → Fin n → ℝ) : ℝ := (∑ u, ∑ v, w u v) / 2

def tail {n : ℕ} (y : Fin n → ℝ) (p : ℝ → Prop) : Finset (Fin n) :=
  Finset.univ.filter fun u => p (y u)

/-- Each key has exactly the number of copies prescribed by the retained demand. -/
structure Population (K : Core) where
  keys : ℕ
  key : Fin K.graph.n → Fin keys
  on_clusters : ∀ u, key (K.rep u) = key u
  demand : Experiment keys
  normalized_mass : total demand.law = 1
  seedScale : ℕ
  seedScale_pos : 0 < seedScale
  positive_seeds : ∀ s, 0 < demand.seed s → 1/(seedScale : ℚ) ≤ demand.seed s
  multiplier : ℕ
  multiplier_pos : 0 < multiplier
  enough_keys : keys ≤ multiplier
  enough_precision : seedScale * demand.denominator (10^6) ≤ multiplier
  fiber_size : ∀ i, (Finset.univ.filter (fun u => key u = i)).card =
    copies multiplier (normalized (fun i => (demand.lower (10^6) i : ℝ)) i)

def Population.original {K : Core} (p : Population K) := p.demand.law

def Population.lower {K : Core} (p : Population K) (i : Fin p.keys) : ℝ := p.demand.lower (10^6) i

/-- The two tails are measured before retaining mass and creating copies. -/
structure Profile (K : Core) where
  population : Population K
  keyScore : Fin population.keys → ℝ
  high : 1/10000 ≤ ∑ i ∈ tail keyScore (fun z => 1/8 ≤ z), population.original i
  low : 1/10000 ≤ ∑ i ∈ tail keyScore (fun z => z ≤ -(1/8)), population.original i
  raw : Fin K.graph.n → Fin K.graph.n → ℝ
  raw_nonnegative : ∀ u v, 0 ≤ raw u v
  upper_capacity : ∀ u v, raw u v ≤ K.graph.capacity u v
  truth_cost : matrixTotal (fun u v =>
    raw u v * |keyScore (population.key u) - keyScore (population.key v)|) ≤ 5
  extra_capacity : matrixTotal (fun u v => (K.graph.capacity u v : ℝ)-raw u v) ≤ 3/2

end

end Lax641446.ThresholdCuts
end

-- Lax641446.KeyGraphs
section
namespace Lax641446.KeyGraphs

open Lax641446.FiniteCuts Lax641446.Clusters Lax641446.ThresholdCuts

open Lax641446.FiniteWeights Lax641446.WeightNormalization Lax641446.WeightReplacement Lax641446.WeightReplication

noncomputable section

def forward (a b : Bool) : ℝ := if a = true ∧ b = false then 1 else 0

def keyCut {k : ℕ} (w : Fin k → Fin k → ℝ) (h : Fin k → Bool) : ℝ :=
  ∑ i, ∑ j, w i j * forward (h i) (h j)

def tethers {K : Core} (p : Population K) (κ : ℝ) (i j : Fin p.keys) : ℝ :=
  let r := normalized p.lower
  let a := auxiliaryWeights (countingWeights p.multiplier r) r
  2 * κ * (a i * r j + a j * r i)

/-- The same key law and comparison matrix serve all colorings. -/
structure SoundModel (K : Core) (κ : ℝ) where
  population : Population K
  center : Fin population.keys → Fin K.graph.n
  key_center : ∀ i, population.key (center i) = i
  cluster : ∀ u, K.rep u = center (population.key u)
  raw : Fin population.keys → Fin population.keys → ℝ
  raw_nonneg : ∀ i j, 0 ≤ raw i j
  capacities : ∀ i j, raw i j + tethers population κ i j ≤ K.graph.capacity (center i) (center j)
  score_gap : ∀ h, 0 < variance population.original h → 100 * κ * variance population.original h < keyCut raw h

end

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

-- Lax641446.CompiledInstances
section
namespace Lax641446.CompiledInstances

open Lax641446.FiniteCuts Lax641446.GapReduction Lax641446.Clusters

open Lax641446.FiniteWeights Lax641446.WeightNormalization

open Lax641446.WeightReplication Lax641446.WeightReplacement

def graphAt (K : Core) (scale base light : ℚ≥0) : Graph :=
  attach K scale (base + (light : ℚ) / K.graph.n) scale.coe_nonneg (by positivity)

def instanceAt (K : Core) (scale base light : ℚ≥0) (t : ℚ) (ht : 0 < t) : Instance where
  graph := graphAt K scale base light
  threshold := t / (K.graph.n : ℚ)^2
  threshold_pos := div_pos ht (sq_pos_of_pos (by exact_mod_cast lt_of_lt_of_le (by decide : 0 < 2) K.graph.two_le))

/-- Polynomial-time writers for the explicit capacity matrix and the optional threshold. -/
structure Writers (K : Formula → Core) : Prop where
  graphs : ∀ a b c : ℚ≥0, Polytime encodeFormula encodeGraph (fun F => graphAt (K F) a b c)
  instances : ∀ (a b c : ℚ≥0) (t : ℚ) (ht : 0 < t),
    let R := fun F => instanceAt (K F) a b c t ht
    Polytime encodeFormula encodeInstance R ∧ ∃ p, OutputBound R p

/-- The replicated graph has a common population, the two positive tails, and the negative comparison bound. -/
axiom construct_scores (q : ℕ) (hq : 0 < q) :
  ∃ (κ : ℕ) (W : ℚ) (K : Formula → Core), q ≤ κ ∧ Writers K ∧
    (∀ F, totalWeight (K F).graph ≤ W) ∧
    (∀ F, Satisfiable F → Nonempty (Lax641446.ThresholdCuts.Profile (K F))) ∧
    (∀ F, ¬ Satisfiable F → Nonempty (Lax641446.KeyGraphs.SoundModel (K F) κ))

end Lax641446.CompiledInstances
end
