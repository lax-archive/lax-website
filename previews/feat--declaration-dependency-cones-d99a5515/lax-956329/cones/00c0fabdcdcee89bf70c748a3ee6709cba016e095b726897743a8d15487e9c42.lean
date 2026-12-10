-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.SetTheory.Cardinal.Finite

-- Lax956329.PermutationCovers
section
namespace Lax956329.PermutationCovers.IsCover
end Lax956329.PermutationCovers.IsCover

namespace Lax956329.PermutationCovers

structure Matchings {D : Type} (B : SimpleGraph D) (O : Type) where
  move : D → D → Equiv.Perm O
  reverse : ∀ {a b}, B.Adj a b → move b a = (move a b).symm

def graph {D O : Type} {B : SimpleGraph D} (M : Matchings B O) : SimpleGraph (D × O) where
  Adj x y := B.Adj x.1 y.1 ∧ M.move x.1 y.1 x.2 = y.2
  symm := ⟨fun _ _ ⟨edge,eq⟩ => ⟨edge.symm, by rw [M.reverse edge,← eq,Equiv.symm_apply_apply]⟩⟩
  loopless := ⟨fun _ h => h.1.ne rfl⟩

end Lax956329.PermutationCovers
end
