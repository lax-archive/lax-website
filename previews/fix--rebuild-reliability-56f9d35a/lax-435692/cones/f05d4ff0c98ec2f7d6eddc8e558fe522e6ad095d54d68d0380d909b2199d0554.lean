-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Set.Lattice
import Mathlib.Logic.Function.Iterate

-- Lax435692.Escape
section
namespace Lax435692.Escape

variable {α : Type*} (P : α → α) (H : Set α)

def locus (k : ℕ) : Set α := {x | ∀ i ≤ k, P^[i] x ∈ H}

axiom image_diff (k : ℕ) :
    P '' (locus P H (k + 1) \ locus P H (k + 2)) ⊆
      locus P H k \ locus P H (k + 1)

end Lax435692.Escape
end
