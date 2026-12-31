-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Sum
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Set.Card

-- Lax633021.CMSO
section
namespace Lax633021.CMSO

variable {V : Type} (G : SimpleGraph V)

abbrev Element := V ⊕ ↥G.edgeSet

def incidence : Element G → Element G → Prop
  | .inl v, .inr e => v ∈ e.val
  | _, _ => False

end Lax633021.CMSO
end
