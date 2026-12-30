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

def demand {n : ℕ} (S : Finset (Fin n)) : ℚ := (S.card : ℚ) * (n - S.card : ℕ)

end Lax641446.Clusters
end

-- Lax641446.ReweightedInstances
section
namespace Lax641446.ReweightedInstances

open Lax641446.FiniteCuts Lax641446.GapReduction Lax641446.Clusters

def No (h : ℕ) (G : Graph) : Prop :=
  ∀ S, (h : ℚ) * demand S / (G.n : ℚ)^2 ≤ G.cutCapacity S

end Lax641446.ReweightedInstances
end

-- Lax113256.PowerCuts
section
namespace Lax113256.PowerCuts

open Lax641446.FiniteCuts

def Tuple (n : ℕ) : ℕ → Type
  | 0 => Unit
  | d+1 => Fin n × Tuple n d

instance instFintypeTuple (n : ℕ) : (d : ℕ) → Fintype (Tuple n d)
  | 0 => inferInstanceAs (Fintype Unit)
  | d+1 => letI := instFintypeTuple n d; inferInstanceAs (Fintype (Fin n × Tuple n d))

def cross (a b : Bool) : ℚ := if a = true ∧ b = false then 1 else 0

def pairs {V : Type} [Fintype V] (f : V → Bool) : ℚ := ∑ u, ∑ v, cross (f u) (f v)

def weighted (J : Graph) (f : Fin J.n → Bool) : ℚ :=
  ∑ u, ∑ v, J.capacity u v * cross (f u) (f v)

/-- The sum of the unscaled cut capacities over all one-coordinate fibers. -/
def fibers (J : Graph) : (d : ℕ) → (Tuple J.n d → Bool) → ℚ
  | 0, _ => 0
  | d+1, f => (∑ x : Tuple J.n d, weighted J (fun i => f (i,x))) +
      ∑ i : Fin J.n, fibers J d (fun x => f (i,x))

axiom sound (J : Graph) (h : ℕ) (negative : Lax641446.ReweightedInstances.No h J)
    (d : ℕ) (f : Tuple J.n d → Bool) :
    h * pairs f ≤ (J.n : ℚ)^(d+1) * fibers J d f

end Lax113256.PowerCuts
end
