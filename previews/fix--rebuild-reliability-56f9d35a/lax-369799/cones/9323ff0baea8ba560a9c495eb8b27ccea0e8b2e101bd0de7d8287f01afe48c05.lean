-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finset.Lattice.Fold
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.EquivFin

-- Lax369799.FiniteRecurrence
section
namespace Lax369799.FiniteRecurrence

def Recurrent {X : Type} (F : ℕ → Set X) : Set X :=
  {x | ∀ N, ∃ k, N ≤ k ∧ x ∈ F k}

axiom eventual_subset {X : Type} [Finite X] (F : ℕ → Set X) :
    ∃ N, ∀ k, N ≤ k → F k ⊆ Recurrent F

end Lax369799.FiniteRecurrence
end
