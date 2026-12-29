-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Fintype.Card

-- Lax490680.Quotas
section
namespace Lax490680.Quotas

open Finset

open scoped Classical

axiom split (C : Type) [Fintype C] (h k : ℕ) (room : 2*h < Fintype.card C) :
    ∃ G : Bool → Finset C, (∀ j, h ≤ (G j).card ∧ (G j).card+h ≤ Fintype.card C) ∧
      ∀ j : Bool, ∀ A : Finset C,
        (G j ∩ A).card = (G j).card - h →
        (A \ G j).card = Fintype.card C - (G j).card - h →
        (∑ c ∈ A, (k / (Fintype.card C - 2*h) + (decide (c ∈ G j)).toNat)) = k + j.toNat

end Lax490680.Quotas
end
