-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finite.Defs
import Mathlib.Order.BoundedOrder.Basic
import Mathlib.Order.Lattice

-- Lax190964.LinearExtensions
section
namespace Lax190964.LinearExtensions

/-- A linear extension of `≤` in which every `t` with `¬ s ≤ t` lies
below `s`. -/
axiom exists_linearExtension {L : Type} [DistribLattice L] [BoundedOrder L]
    [Nontrivial L] [Finite L] (s : L) :
    ∃ r : L → L → Prop,
      (∀ a, r a a) ∧ (∀ a b c, r a b → r b c → r a c) ∧
      (∀ a b, r a b → r b a → a = b) ∧ (∀ a b, r a b ∨ r b a) ∧
      (∀ a b, a ≤ b → r a b) ∧ ∀ t, ¬ s ≤ t → r t s

end Lax190964.LinearExtensions
end
