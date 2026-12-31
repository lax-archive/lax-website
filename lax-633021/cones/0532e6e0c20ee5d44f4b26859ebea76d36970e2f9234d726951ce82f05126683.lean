-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Sum
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Set.Card

-- Lax633021.CMSO
section
namespace Lax633021.CMSO
end Lax633021.CMSO
end

-- Lax633021.InterfaceTypes
section
namespace Lax633021.InterfaceTypes

open CMSO

structure Side (b : ℕ) where
  V : Type
  [finite : Finite V]
  vertex : V → Prop
  incident : V → V → Prop
  mark : V → Fin b → Prop

attribute [instance] Side.finite

variable {b : ℕ}

def crossing (L R : Side b) : L.V ⊕ R.V → L.V ⊕ R.V → Prop
  | .inl u, .inl e => L.incident u e
  | .inr u, .inr e => R.incident u e
  | .inl u, .inr e => ∃ i, L.mark u i ∧ R.mark e i
  | .inr _, .inl _ => False

end Lax633021.InterfaceTypes
end
