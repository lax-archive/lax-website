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

variable {h : ℝ ≃o ℝ} {Z : Finset ℝ} {C : Set ℝ}

def blockIndex {b : ℕ} (r : Fin b) (i : ℕ) : ℤ :=
  ((i : ℤ) - (r.val : ℤ)) / (b : ℤ)

variable {ι : Type} {A : Finset ι} {time : ι → ℝ} {b : ℕ}

end Lax610153.FiniteBlocks
end
