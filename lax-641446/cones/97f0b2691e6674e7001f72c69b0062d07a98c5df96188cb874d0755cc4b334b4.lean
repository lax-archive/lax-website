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
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Fin.VecNotation
import Mathlib.Data.Finset.Max
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.List.OfFn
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

-- Lax641446.LineSupport
section
namespace Lax641446.LineSupport

variable {K V : Type} [Field K] [Fintype K] [AddCommGroup V] [Fintype V] [Module K V]

noncomputable section

open scoped Classical

def density (s : Finset V) : ℝ := s.card / (Fintype.card V : ℝ)

def stepMass (w : V → ℝ) (s : Finset V) (x : V) : ℝ := ∑ h, if x+h ∈ s then w h else 0

/-- The internal-edge estimate multiplied by the size of the starting set. -/
def InternalEdgeBound (w : V → ℝ) (ε : ℝ) : Prop := ∀ s : Finset V, s.Nonempty →
  ∑ x ∈ s, stepMass w s x ≤ s.card * (density s + ε)

end

end Lax641446.LineSupport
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

end

end Lax641446.RankWalk
end

-- Lax641446.BankAffinity
section
namespace Lax641446.BankAffinity

open Lax641446.LineSupport Lax641446.ExteriorSelection

open scoped Classical BigOperators

noncomputable section

variable {K V : Type} [Field K] [Fintype K] [AddCommGroup V] [Fintype V] [Module K V]

def Along (H : Finset V) (d : ℕ) (f : V → K) : Prop :=
  ∀ x : V, ∀ h∈H, ∃ p : Polynomial K, p.natDegree ≤ d ∧ ∀ a : K, p.eval a = f (x+a • h)

def diff (f : V → K) (v : V) (x : V) := f (x+v)-f x

/-- The common directions after intersecting the pullbacks of the corrected line directions. -/
structure Geometry (D : Law V) (H : Finset V) (ρ μ : ℝ) : Prop where
  scalar : ∀ (a : Kˣ) (h : V), D.weight ((a:K) • h) = D.weight h
  outside : ∑ h ∈ (Finset.univ \ H), D.weight h ≤ ρ
  internal : InternalEdgeBound D.weight μ

def kappa (K : Type) [Field K] [Fintype K] (ρ μ : ℝ) := 1-ρ-6/(Fintype.card Kˣ:ℝ)-μ

end

end Lax641446.BankAffinity
end

-- Lax641446.BankShifts
section
namespace Lax641446.BankShifts

open Lax641446.BankAffinity Lax641446.LineSupport Lax641446.ExteriorSelection

open scoped Classical BigOperators

noncomputable section

variable {K V : Type} [Field K] [AddCommGroup V] [Module K V]

def AffineOn (B : Submodule K V) (f : V → K) : Prop :=
  ∀ x, ∃ l : B →ₗ[K] K, ∀ v : B, diff f (v:V) x = l v

end

end Lax641446.BankShifts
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

def fetch (P : G u → K) (s : Name) (A : G u) := P (A+select u std k s)-P A

def mainValue (F : Formula) (address : ℕ → Finset (Fin d)) (P : G u → K) (e : Equation) (A : G u) : K :=
  let x (i : Fin 3) := fetch u std k P .assignment (permute u i A)
  let y (a : Pattern) := fetch u std k P (.gate false a) A
  let z (a : Pattern) := fetch u std k P (.gate true a) A
  let bit (a : Pattern) (i : Fin 3) := matchValue (x i) (a i)
  match e with
  | .boolean => x 0*x 0-x 0
  | .first a => y a-publicTable F address a (flatten u (addressData u A))*bit a 0
  | .second a => z a-bit a 1*bit a 2
  | .exclusion a => y a*z a

def step (f : G u → K) (r : Bool) (B : AddressBlocks u) (A : G u) := f (A+put u r B)-f A

def slackValue (P : G u → K) (e : Equation) (A : G u) : K :=
  let t := addressData u A
  let l (i : Fin 3) := fetch u std k P (.slack e i)
  let v := offBlocks u std t
  let w := diagonalBlocks u std (fun x => x-1) t
  let z := diagonalBlocks u std (fun x => x^2-x) t
  step u (l 0) false v A + step u (step u (l 1) true w) false v A + step u (l 2) false z A

def Required (s : Fin 3) (r : Bool) : Prop := r=false ∨ s=1

end

end Lax641446.MatrixVerifier
end

-- Lax641446.MatrixBankMaps
section
namespace Lax641446.MatrixBankMaps

open Lax641446.MatrixVerifier Lax641446.BlockLayout Lax641446.RankWalk Lax641446.BankAffinity

open scoped BigOperators Classical

noncomputable section

variable {K : Type} [Field K] {d m : ℕ} (u : Fin m → Vec K d)

def insertion (r : Bool) : AddressBlocks u →ₗ[K] G u where
  toFun := put u r
  map_add' a b := by
    funext i j; rcases i with (i|⟨c,i⟩)|i <;> rcases j with (j|⟨e,j⟩)|j <;> simp [put,ite_add_zero]
  map_smul' x a := by
    funext i j; rcases i with (i|⟨c,i⟩)|i <;> rcases j with (j|⟨e,j⟩)|j <;> simp [put,smul_ite]

variable (std : ∀ i, ∃ j, u j=Pi.single i 1)

end

end Lax641446.MatrixBankMaps
end

-- Lax641446.FieldQuestions
section
namespace Lax641446.FieldQuestions
end Lax641446.FieldQuestions
end

-- Lax641446.QueryLists
section
namespace Lax641446.QueryLists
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

def scaleBlock (a : K) (v : AddressBlocks u) : AddressBlocks u := a • v

def errorValue (F : Formula) (address : ℕ → Finset (Fin d)) (P : G u → K) : (t : Kind K) → Parameters u t → G u → K
  | .clause e,_,A => mainValue u std k F address P e A-slackValue u std k P e A
  | .invariance,v,A => fetch u std k P .assignment (A+v.val)-fetch u std k P .assignment A
  | .additive e ⟨⟨s,r⟩,_⟩,(v,w),A => step u (step u (fetch u std k P (.slack e s)) r v) r w A
  | .homogeneous e ⟨⟨s,r⟩,_⟩ a,v,A =>
    step u (fetch u std k P (.slack e s)) r (scaleBlock u a v) A-a*step u (fetch u std k P (.slack e s)) r v A

variable {b : ℕ} (p : Presentation b) {d m : ℕ} (v : Fin m → Vec p.K d)
  (h : ∀ i, ∃ j, v j=Pi.single i 1) (i : Fin d) (e : G v ≃ p.space)
  (F : Formula) (address : ℕ → Finset (Fin d)) (t : Kind p.K)

end

end Lax641446.MatrixQuestions
end

-- Lax641446.MatrixStability
section
namespace Lax641446.MatrixStability

open Lax641446.MatrixQuestions Lax641446.MatrixBankMaps Lax641446.MatrixVerifier Lax641446.ClauseOracle

open Lax641446.ClauseInterpolation Lax641446.BlockLayout Lax641446.RankWalk Lax641446.GapReduction

open Lax641446.BankAffinity Lax641446.BankShifts Lax641446.ExteriorSelection Lax641446.FiniteWeights

open scoped BigOperators Classical

noncomputable section

variable {K : Type} [Field K] [Fintype K] {d m : ℕ} (u : Fin m → Vec K d)

variable (std : ∀ i, ∃ j, u j=Pi.single i 1) (k : Fin d)

variable (F : Formula) (address : ℕ → Finset (Fin d)) (P : G u → K)

def Small (τ : ℝ) : Prop := ∀ t : Kind K, (𝔼 z : Parameters u t, 𝔼 A : G u,
    indicator (decide (errorValue u std k F address P t z A≠0))) ≤ τ

axiom exactTests (D : Law (G u)) (H : Finset (G u)) (ρ μ τ : ℝ)
    (geo : Geometry (K:=K) D H ρ μ) (lines : Along H 2 P) (nn : 0≤τ)
    (margin : 4*τ<kappa K ρ μ) (small : Small u std k F address P τ) :
    (∀ (A V : G u), V (addr 0) (addr 0)=0 → fetch u std k P .assignment (A+V)=fetch u std k P .assignment A) ∧
    ∀ (e : Equation) (s : Fin 3) (r : Bool), Required s r →
      AffineOn (LinearMap.range (insertion u r)) (fetch u std k P (.slack e s))

end

end Lax641446.MatrixStability
end
