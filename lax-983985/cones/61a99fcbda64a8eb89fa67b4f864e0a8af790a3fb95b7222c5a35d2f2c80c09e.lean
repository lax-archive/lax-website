-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Hamiltonian

-- Lax983985.Weights
section
open Finset

open scoped Classical

noncomputable section

namespace Lax983985.Weights

structure Kernel (V : Type) [Fintype V] where
  w : V → V → ℝ
  nn : ∀ x y, 0 ≤ w x y
  symm : ∀ x y, w x y = w y x
  total : ∀ x, ∑ y, w x y = 1

variable {V : Type} [Fintype V]

def supported (G : SimpleGraph V) (W : Kernel V) :=
  ∀ x y, ¬ G.Adj x y → W.w x y = 0

end Lax983985.Weights

end
end
