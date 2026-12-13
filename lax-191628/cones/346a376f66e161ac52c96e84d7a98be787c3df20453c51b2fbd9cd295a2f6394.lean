-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.Floor.Semiring
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Combinatorics.SimpleGraph.Coloring.Vertex

-- Lax191628.Geometry
section
namespace Lax191628.Geometry

variable {V D : Type} [LinearOrder D] {n : ℕ}

def Isolated (π : Equiv.Perm (Fin n)) (p q : Fin n) : Prop :=
  p ≠ q ∧ ∃ a b c d : ℝ, ∀ i : Fin n,
    ((i.val : ℝ) ∈ Set.Icc a b ∧ ((π i).val : ℝ) ∈ Set.Icc c d) ↔ i = p ∨ i = q

end Lax191628.Geometry
end

-- Lax191628.Chromatic
section
namespace Lax191628.Chromatic

open Geometry Real

def graph {n : ℕ} (π : Equiv.Perm (Fin n)) : SimpleGraph (Fin n) where
  Adj := Isolated π
  symm := by
    constructor
    rintro p q ⟨hne,a,b,c,d,h⟩
    exact ⟨hne.symm,a,b,c,d,fun i => (h i).trans or_comm⟩
  loopless := ⟨fun _ h => h.1 rfl⟩

def Bound : Prop :=
  ∃ c : ℝ, 0 < c ∧ ∃ n₀ : ℕ, ∀ n : ℕ, n₀ ≤ n →
    ∃ π : Equiv.Perm (Fin n),
      (⌈exp (c * log n / log (log n))⌉₊ : ℕ) ≤ (graph π).chromaticNumber

axiom chromatic : Bound

end Lax191628.Chromatic
end
