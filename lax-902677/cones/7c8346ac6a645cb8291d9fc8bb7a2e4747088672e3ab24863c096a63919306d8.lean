-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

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
