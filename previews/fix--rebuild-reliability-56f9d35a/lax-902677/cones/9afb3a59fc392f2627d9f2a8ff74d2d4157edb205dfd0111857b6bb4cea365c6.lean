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

end Lax902677.Labels
end

-- Lax902677.RootLabels
section
namespace Lax902677.RootLabels
end Lax902677.RootLabels
end

-- Lax902677.BelowRoot
section
namespace Lax902677.BelowRoot

open Labels RootLabels

def continuing {V : Type} (G : SimpleGraph V) (r : V) : Set V :=
  {v | G.Adj v r ∧ ¬ leafAt G v r}

end Lax902677.BelowRoot
end
