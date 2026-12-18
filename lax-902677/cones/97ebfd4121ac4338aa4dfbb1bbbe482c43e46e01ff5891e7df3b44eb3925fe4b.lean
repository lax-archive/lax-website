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

end Lax902677.Labels
end

-- Lax902677.Skeleton
section
namespace Lax902677.Skeleton

open Labels Finset

open scoped Classical

noncomputable section

variable {n : ℕ}

def internalCount (G : SimpleGraph (Fin n)) : ℕ :=
  (univ \ univ.biUnion (fun r => univ.filter fun v => leafAt G v r)).card

end

end Lax902677.Skeleton
end
