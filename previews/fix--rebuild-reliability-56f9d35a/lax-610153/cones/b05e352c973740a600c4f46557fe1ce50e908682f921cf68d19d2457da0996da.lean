-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finset.Max
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Card
import Mathlib.Order.Hom.Basic
import Mathlib.Order.Interval.Set.OrdConnectedComponent

-- Lax610153.ReturnComponents
section
namespace Lax610153.ReturnComponents
end Lax610153.ReturnComponents
end

-- Lax610153.FiniteBlocks
section
namespace Lax610153.FiniteBlocks

open Lax610153.ReturnComponents

open scoped Classical

structure ElementaryIntervals (h : ℝ ≃o ℝ) (Z : Finset ℝ) (C : Set ℝ) where
  clock : ℝ ≃o ℝ
  direction : clock = h ∨ clock = h.symm
  start : ℝ
  size : ℕ
  positive : 0 < size
  endpoint : ℕ → ℝ
  first : endpoint 0 = start
  step : ∀ i, endpoint (i + 1) = clock (endpoint i)
  increasing : StrictMono endpoint
  samples : ∀ x ∈ Z, x ∈ C → ∃ i : Fin size, x ∈ Set.Ico (endpoint i.val) (endpoint (i.val + 1))
  contained : ∀ i : Fin size, Set.Ico (endpoint i.val) (endpoint (i.val + 1)) ⊆ C
  leftmost : IsLeast ((↑Z : Set ℝ) ∩ C) start
  lastAbove : ∀ x ∈ Z, x ∈ C → x < endpoint size

variable {h : ℝ ≃o ℝ} {Z : Finset ℝ} {C : Set ℝ}

def elementary (L : ElementaryIntervals h Z C) (i : Fin L.size) : Set ℝ :=
  Set.Ico (L.endpoint i.val) (L.endpoint (i.val + 1))

def blockIndex {b : ℕ} (r : Fin b) (i : ℕ) : ℤ :=
  ((i : ℤ) - (r.val : ℤ)) / (b : ℤ)

def movingBlock (L : ElementaryIntervals h Z C) {b : ℕ} (r : Fin b) (q : ℤ) : Set ℝ :=
  {x | ∃ i : Fin L.size, blockIndex r i.val = q ∧ x ∈ elementary L i}

variable {ι : Type} {A : Finset ι} {time : ι → ℝ} {b : ℕ}

end Lax610153.FiniteBlocks
end
