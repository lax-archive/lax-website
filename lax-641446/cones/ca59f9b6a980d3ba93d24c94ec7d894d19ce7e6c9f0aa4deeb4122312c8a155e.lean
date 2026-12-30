-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Max
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.List.OfFn
import Mathlib.Data.Real.Basic
import Mathlib.Tactic
import Mathlib.Tactic.Positivity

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

/-- Each unordered separated pair occurs once, with its endpoint in `S` first. -/
def Graph.cutCapacity (G : Graph) (S : Finset (Fin G.n)) : ℚ :=
  ∑ i ∈ S, ∑ j ∈ Finset.univ \ S, G.capacity i j

end Lax641446.FiniteCuts
end

-- Lax641446.GapReduction
section
namespace Lax641446.GapReduction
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

def rounded (K : Core) (S : Finset (Fin K.graph.n)) : Finset (Fin K.graph.n) :=
  Finset.univ.filter fun v => K.rep v ∈ S

def Balanced {n : ℕ} (S : Finset (Fin n)) : Prop :=
  n ≤ 40000 * S.card ∧ n ≤ 40000 * (n - S.card)

end Lax641446.Clusters
end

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

def Experiment.lower (X : Experiment keys) (precision : ℕ) : Fin keys → ℚ :=
  push X.seed (fun s j => floorEntry (X.denominator precision) (X.entry (X.pattern s) j)) X.key

end

end Lax641446.RationalTables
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

axiom balanced_cut (K : Core) (p : Profile K) :
  ∃ S, rounded K S = S ∧ Balanced S ∧ K.graph.cutCapacity S ≤ 22

end

end Lax641446.ThresholdCuts
end
