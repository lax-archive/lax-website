-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finset.Union
import Mathlib.Data.Fintype.Card

-- Lax490680.Allocation
section
namespace Lax490680.Allocation

open Finset

variable {R N P : Type}

def Serves (M : R → N → Finset P) (X : Finset N) (U : Finset R) : Prop :=
  ∃ row : N → P → R, (∀ x ∈ X, ∀ b, row x b ∈ U ∧ b ∈ M (row x b) x) ∧
    ∀ x ∈ X, ∀ b, ∀ y ∈ X, ∀ c, row x b = row y c → x = y ∧ b = c

end Lax490680.Allocation
end
