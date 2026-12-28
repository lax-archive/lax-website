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

/-- Theorem 5 (§1.5). The first equality persists for every self-map. -/
axiom theorem_5_permanent {k : ℕ} (h : locus P H k = locus P H (k + 1)) :
    ∀ j, k ≤ j → locus P H j = locus P H k

end Lax435692.Escape
end
