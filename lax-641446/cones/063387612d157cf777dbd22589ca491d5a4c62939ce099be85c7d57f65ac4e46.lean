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

end Lax641446.Clusters
end

-- Lax641446.FiniteWeights
section
namespace Lax641446.FiniteWeights

variable {ι : Type*} [Fintype ι]

def indicator (b : Bool) : ℝ := if b then 1 else 0

def disagree (b c : Bool) : ℝ := if b = c then 0 else 1

def total (w : ι → ℝ) : ℝ := ∑ i, w i

def mass (w : ι → ℝ) (h : ι → Bool) : ℝ := ∑ i, w i * indicator (h i)

def variance (w : ι → ℝ) (h : ι → Bool) : ℝ := mass w h * (1 - mass w h)

/-- The weight of a disagreement for two independent draws (not necessarily normalized). -/
def disagreement (w u : ι → ℝ) (h : ι → Bool) : ℝ :=
  ∑ i, w i * ∑ j, u j * disagree (h i) (h j)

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

axiom sound_cut {K : Core} {κ : ℝ} (p : SoundModel K κ) (hκ : 0 ≤ κ)
    (S : Finset (Fin K.graph.n)) (fixed : rounded K S = S) :
    let r := normalized p.population.lower
    let w := countingWeights p.population.multiplier r
    ∃ h : Fin p.population.keys → Bool, (S.card : ℝ) / K.graph.n = mass w h ∧
      2 * κ * disagreement (auxiliaryWeights w r) r h ≤ K.graph.cutCapacity S ∧
      keyCut p.raw h ≤ K.graph.cutCapacity S

end

end Lax641446.KeyGraphs
end
