-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Computability.DFA
import Mathlib.Computability.Language
import Mathlib.Computability.Primrec.List
import Mathlib.Order.Fin.Basic

-- Lax696206.DTDs
section
namespace Lax696206.DTDs
end Lax696206.DTDs
end

-- Lax696206.StreamabilityProblem
section
namespace Lax696206.StreamabilityProblem

open Lax696206.DTDs

/-- A coded finite automaton: a transition table and a list of accepting states. -/
structure AutomatonCode where
  /-- The transition table: row `q` lists the states `q · 0, q · 1, …`. -/
  table : List (List ℕ)
  /-- The accepting states. -/
  accepting : List ℕ

/-- A coded automaton is the pair of its two lists. -/
def automatonCodeEquiv : AutomatonCode ≃ List (List ℕ) × List ℕ where
  toFun c := (c.table, c.accepting)
  invFun x := ⟨x.1, x.2⟩
  left_inv := fun _ => rfl
  right_inv := fun _ => rfl

end Lax696206.StreamabilityProblem
end
