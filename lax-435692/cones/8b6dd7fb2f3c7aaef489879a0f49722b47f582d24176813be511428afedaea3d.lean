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

def Stays (k : ℕ) : Prop :=
  ∀ x ∈ locus P H k, ∀ i : ℕ, P^[i] x ∈ H

axiom orbit_iff (k : ℕ) : Stays P H k ↔ locus P H k = ⋂ j, locus P H j

end Lax435692.Escape
end
