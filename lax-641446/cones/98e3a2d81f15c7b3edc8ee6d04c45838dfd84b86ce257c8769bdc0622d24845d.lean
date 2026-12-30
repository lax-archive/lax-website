-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Data.Finset.Max
import Mathlib.Data.Fintype.Powerset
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

/-- A nonempty proper subset of the vertices. -/
def IsCut {n : ℕ} (S : Finset (Fin n)) : Prop := 0 < S.card ∧ S.card < n

instance {n : ℕ} (S : Finset (Fin n)) : Decidable (IsCut S) :=
  inferInstanceAs (Decidable (0 < S.card ∧ S.card < n))

def cuts (n : ℕ) : Finset (Finset (Fin n)) := Finset.univ.filter IsCut

@[simp] theorem mem_cuts {n : ℕ} {S : Finset (Fin n)} : S ∈ cuts n ↔ IsCut S := by
  simp [cuts]

theorem cuts_nonempty (G : Graph) : (cuts G.n).Nonempty := by
  have hn : 0 < G.n := lt_of_lt_of_le (by decide : 0 < 2) G.two_le
  refine ⟨{⟨0, hn⟩}, mem_cuts.mpr ?_⟩
  simpa [IsCut] using (show 0 < 1 ∧ 1 < G.n from ⟨by decide, by have := G.two_le; omega⟩)

/-- Each unordered separated pair occurs once, with its endpoint in `S` first. -/
def Graph.cutCapacity (G : Graph) (S : Finset (Fin G.n)) : ℚ :=
  ∑ i ∈ S, ∑ j ∈ Finset.univ \ S, G.capacity i j

def Graph.cutRatio (G : Graph) (S : Finset (Fin G.n)) : ℚ :=
  G.cutCapacity S / ((S.card : ℚ) * (G.n - S.card : ℕ))

/-- The actual minimum over all nonempty proper cuts, not a relaxation. -/
def Graph.phi (G : Graph) : ℚ :=
  ((cuts G.n).image G.cutRatio).min' ((cuts_nonempty G).image _)

/-- Every finite instance has an optimal proper cut. -/
axiom attained (G : Graph) : ∃ S : Finset (Fin G.n), IsCut S ∧ G.cutRatio S = G.phi

end Lax641446.FiniteCuts
end
