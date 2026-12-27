-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Topology.UnitInterval

-- Lax552819.LocalColorings
section
namespace Lax552819.LocalColorings

variable {V : Type} {r : ℕ}

def Proper (F : SimpleGraph V) (S : Set V) (a : V → Fin r) : Prop :=
  ∀ u ∈ S, ∀ v ∈ S, F.Adj u v → a u ≠ a v

/-- Values outside the domain are irrelevant. Different labels must
differ on the domain. -/
def Valid (F : SimpleGraph V) (S : Set V) (P : Finset (V → Fin r)) : Prop :=
  (∀ a ∈ P, Proper F S a) ∧
  (∀ a ∈ P, ∀ b ∈ P, S.EqOn a b → a = b)

end Lax552819.LocalColorings
end
