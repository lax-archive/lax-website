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
import Mathlib.Data.Rat.Floor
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

def Experiment.denominator (X : Experiment keys) (precision : ℕ) : ℕ :=
  precision * (X.slots + 1)

def floorEntry (d : ℕ) (x : ℝ) : ℚ := (⌊(d : ℝ) * x⌋₊ : ℚ) / d

def ceilEntry (d : ℕ) (x : ℝ) : ℚ := (⌈(d : ℝ) * x⌉₊ : ℚ) / d

def Experiment.lower (X : Experiment keys) (precision : ℕ) : Fin keys → ℚ :=
  push X.seed (fun s j => floorEntry (X.denominator precision) (X.entry (X.pattern s) j)) X.key

def Experiment.upper (X : Experiment keys) (precision : ℕ) : Fin keys → ℚ :=
  push X.seed (fun s j => ceilEntry (X.denominator precision) (X.entry (X.pattern s) j)) X.key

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

end Lax641446.Clusters
end

-- Lax641446.WeightNormalization
section
namespace Lax641446.WeightNormalization
end Lax641446.WeightNormalization
end

-- Lax641446.WeightReplacement
section
namespace Lax641446.WeightReplacement
end Lax641446.WeightReplacement
end

-- Lax641446.WeightReplication
section
namespace Lax641446.WeightReplication

open Lax641446.FiniteWeights

open Lax641446.WeightReplacement

variable {ι : Type*} [Fintype ι]

noncomputable def copies (K : ℕ) (p : ℝ) : ℕ := if 0 < p then ⌈(K : ℝ) * p⌉₊ else 1

end Lax641446.WeightReplication
end

-- Lax641446.ThresholdCuts
section
namespace Lax641446.ThresholdCuts
end Lax641446.ThresholdCuts
end

-- Lax641446.KeyGraphs
section
namespace Lax641446.KeyGraphs
end Lax641446.KeyGraphs
end

-- Lax641446.KeyExpansion
section
namespace Lax641446.KeyExpansion

open Lax641446.FiniteCuts Lax641446.Clusters Lax641446.ThresholdCuts

noncomputable section

structure Blocks where
  keys : ℕ
  two_keys : 2 ≤ keys
  count : Fin keys → ℕ
  positive : ∀ i, 0 < count i

namespace Blocks

variable (B : Blocks)

def order := ∑ i, B.count i

def number : (i : Fin B.keys) × Fin (B.count i) ≃ Fin B.order := finSigmaFinEquiv

def key (v : Fin B.order) := (B.number.symm v).1

def center (i : Fin B.keys) := B.number ⟨i,⟨0,B.positive i⟩⟩

@[simp] theorem key_center (i : Fin B.keys) : B.key (B.center i) = i := by simp [key,center]

def place {A : Type} [Zero A] (f : Fin B.keys → A) (v : Fin B.order) : A :=
  if B.center (B.key v) = v then f (B.key v) else 0

def lift {A : Type} [Zero A] (w : Fin B.keys → Fin B.keys → A) (u v : Fin B.order) : A :=
  B.place (fun i => B.place (w i) v) u

def core (w : Fin B.keys → Fin B.keys → ℚ) (nonneg : ∀ i j, 0 ≤ w i j)
    (sym : ∀ i j, w i j = w j i) (diag : ∀ i, w i i = 0) : Core where
  graph :=
    { n := B.order
      two_le := B.two_keys.trans (by
        have one := Finset.sum_le_sum (s := Finset.univ) (f := fun _ => 1) (g := B.count) (fun i _ => B.positive i)
        simpa [order] using one)
      capacity := B.lift w
      nonnegative u v := by
        unfold lift place
        split <;> first | exact le_rfl | split <;> first | exact nonneg _ _ | exact le_rfl
      symmetric u v := by
        by_cases x : B.center (B.key u) = u <;> by_cases y : B.center (B.key v) = v <;>
          simp [lift,place,x,y,sym (B.key u) (B.key v)]
      diagonal u := by simp [lift,place,diag] }
  rep v := B.center (B.key v)
  fixed v := by simp
  supported u v h := by
    by_contra! hn
    by_cases x : B.center (B.key u) = u
    · have y := hn x
      simp [lift,place,x,y] at h
    · simp [lift,place,x] at h

end Blocks

end

end Lax641446.KeyExpansion
end

-- Lax641446.ScoreTables
section
namespace Lax641446.ScoreTables

open Lax641446.FiniteCuts Lax641446.Clusters Lax641446.FiniteWeights Lax641446.RationalTables

open Lax641446.ThresholdCuts Lax641446.KeyGraphs Lax641446.KeyExpansion

open Lax641446.WeightReplication Lax641446.WeightNormalization

structure Tables where
  keys : ℕ
  two : 2 ≤ keys
  demand : Experiment keys
  comparison : Experiment (keys*keys)
  norm : total demand.law = 1
  seedScale : ℕ
  positive : 0 < seedScale
  seeds : ∀ s, 0 < demand.seed s → 1/(seedScale : ℚ) ≤ demand.seed s

noncomputable section

open scoped Classical

namespace Tables

variable (T : Tables)

def multiplier (κ : ℕ) := (4*κ+1)*T.keys + T.seedScale*T.demand.denominator (10^6) + 1

def retained (i : Fin T.keys) : ℚ := T.demand.lower (10^6) i / ∑ j, T.demand.lower (10^6) j

def blocks (κ : ℕ) : Blocks where
  keys := T.keys
  two_keys := T.two
  count i := copies (T.multiplier κ) (T.retained i)
  positive i := by
    unfold copies
    split
    · exact Nat.ceil_pos.mpr (mul_pos (Nat.cast_pos.mpr (Nat.zero_lt_succ _)) ‹_›)
    · decide

def auxiliary (κ : ℕ) (i : Fin T.keys) : ℚ := if T.retained i = 0 then
    ((T.blocks κ).count i : ℚ) / (T.blocks κ).order else 0

def tether (κ : ℕ) (i j : Fin T.keys) : ℚ :=
  2*κ*(T.auxiliary κ i*T.retained j + T.auxiliary κ j*T.retained i)

def combine {A : Type} [AddMonoid A] (x : Fin (T.keys*T.keys) → A) (i j : Fin T.keys) : A :=
  if i = j then 0 else x (finProdFinEquiv (i,j)) + x (finProdFinEquiv (j,i))

def upper := T.combine (T.comparison.upper 1)

private theorem push_nonneg {n : ℕ} (X : Experiment n) (f : Fin X.seeds → Fin X.slots → ℚ)
    (hf : ∀ s j, 0 ≤ f s j) (i : Fin n) : 0 ≤ push X.seed f X.key i := by
  apply Finset.sum_nonneg
  intro s _
  apply mul_nonneg (X.seed_nonneg s)
  apply Finset.sum_nonneg
  intro j _
  split <;> first | exact hf s j | exact le_rfl

theorem retained_nonneg (i : Fin T.keys) : 0 ≤ T.retained i := by
  have h (j : Fin T.keys) : 0 ≤ T.demand.lower (10^6) j := by
    apply push_nonneg
    intro _ _
    exact div_nonneg (Nat.cast_nonneg _) (Nat.cast_nonneg _)
  exact div_nonneg (h i) (Finset.sum_nonneg fun j _ => h j)

theorem upper_nonneg (i j : Fin T.keys) : 0 ≤ T.upper i j := by
  have h (t : Fin (T.keys*T.keys)) : 0 ≤ T.comparison.upper 1 t := by
    apply push_nonneg
    intro _ _
    exact div_nonneg (Nat.cast_nonneg _) (Nat.cast_nonneg _)
  unfold upper combine
  split <;> first | exact le_rfl | exact add_nonneg (h _) (h _)

def core (κ : ℕ) : Core := (T.blocks κ).core (fun i j => T.upper i j + T.tether κ i j)
  (fun (i j : Fin T.keys) => by
    have aux (v : Fin T.keys) : 0 ≤ T.auxiliary κ v := by unfold auxiliary; split <;> positivity
    exact add_nonneg (T.upper_nonneg _ _) (mul_nonneg (by positivity) (add_nonneg
      (mul_nonneg (aux i) (T.retained_nonneg j)) (mul_nonneg (aux j) (T.retained_nonneg i)))))
  (fun (i j : Fin T.keys) => by
    by_cases eq : i = j
    · subst j; rfl
    · simp [upper,combine,tether,eq,Ne.symm eq,add_comm])
  (fun (i : Fin T.keys) => by by_cases z : T.retained i = 0 <;> simp [upper,combine,tether,auxiliary,z])

end Tables

end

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

-- Lax641446.SeedTables
section
namespace Lax641446.SeedTables

open Lax641446.IntegerReplication Lax641446.RationalTables Lax641446.TableWriters Lax641446.ReplicatedMatrix

open Lax641446.GapReduction Lax641446.ScoreTables Lax641446.MatrixEncoding Lax641446.CompiledInstances

structure Menu where
  patterns : ℕ
  slots : ℕ
  cell : Fin patterns → Fin slots → ℕ

def Menu.entry (M : Menu) (p j : ℕ) :=
  ∑ a : Fin M.patterns, ∑ v : Fin M.slots, if p=a.val ∧ j=v.val then M.cell a v else 0

structure Seeds where
  count : ℕ
  denominator : ℕ
  weight : ℕ → ℕ
  pattern : ℕ → ℕ
  key : ℕ → ℕ → ℕ

noncomputable def roundedEntry (up : Bool) (d : ℕ) (x : ℝ) := if up then ⌈(d:ℝ)*x⌉₊ else ⌊(d:ℝ)*x⌋₊

structure Presents {k : ℕ} (S : Seeds) (M : Menu) (X : Experiment k) (p : ℕ) (up : Bool) : Prop where
  count : S.count=X.seeds
  slots : M.slots=X.slots
  positive : 0<S.denominator
  weights : ∀ s : Fin X.seeds, X.seed s=(S.weight s:ℚ)/S.denominator
  keys : ∀ (s : Fin X.seeds) (j : Fin X.slots), S.key s j=(X.key s j).val
  entries : ∀ (s : Fin X.seeds) (j : Fin X.slots),
    M.entry (S.pattern s) j=roundedEntry up (X.denominator p) (X.entry (X.pattern s) j)

structure Programs (S : BitString → Seeds) : Prop where
  count : Polytime id unary (fun z => (S z).count)
  denominator : Polytime id unary (fun z => (S z).denominator)
  weight : Polytime oneIndex unary (fun p => (S p.1).weight p.2)
  pattern : Polytime oneIndex unary (fun p => (S p.1).pattern p.2)
  key : Polytime indexCode unary (fun p => (S p.1.1).key p.1.2 p.2)

axiom writers (T : Formula → Tables) (κ : ℕ) (d c : Menu) (S U : BitString → Seeds) (keys mult : BitString → ℕ)
    (ds : Programs S) (cs : Programs U) (keysRun : Polytime id unary keys) (multRun : Polytime id unary mult)
    (sizes : ∀ F, keys (encodeFormula F)=(T F).keys ∧ mult (encodeFormula F)=(T F).multiplier κ)
    (demand : ∀ F, Presents (S (encodeFormula F)) d (T F).demand (10^6) false)
    (comparison : ∀ F, Presents (U (encodeFormula F)) c (T F).comparison 1 true) : Writers (fun F => (T F).core κ)

end Lax641446.SeedTables
end
