-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Data.ZMod.Basic

-- Lax902677.Labels
section
namespace Lax902677.Labels

variable {V A : Type*}

def leafAt (G : SimpleGraph V) (v r : V) : Prop :=
  G.Adj v r ∧ ∀ w, G.Adj v w → w = r

noncomputable def leaves (G : SimpleGraph V) (r : V) : ℕ :=
  {v | leafAt G v r}.ncard

end Lax902677.Labels
end

-- Lax902677.Skeleton
section
namespace Lax902677.Skeleton
end Lax902677.Skeleton
end

-- Lax902677.Spread
section
namespace Lax902677.Spread

open Labels Skeleton

noncomputable section

def ranking {n : ℕ} (G : SimpleGraph (Fin n)) : List (Fin n) :=
  (Finset.univ : Finset (Fin n)).toList.mergeSort
    (fun u v => decide (leaves G v ≤ leaves G u))

def quota {n : ℕ} (G : SimpleGraph (Fin n)) (j : ℕ) : ℕ :=
  if h : j < (ranking G).length then leaves G ((ranking G)[j]'h) else 0

end

end Lax902677.Spread
end
