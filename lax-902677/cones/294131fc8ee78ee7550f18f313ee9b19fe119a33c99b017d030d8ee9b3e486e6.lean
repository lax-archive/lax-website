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

def core (G : SimpleGraph (Fin n)) : Set (Fin n) :=
  {v | ¬ (G.neighborSet v).Subsingleton}

def parents (G : SimpleGraph (Fin n)) [Fintype (core G)] : ℕ :=
  (univ.filter fun v : core G => ∃ w, leafAt G w v.val).card

end

end Lax902677.Skeleton
end
