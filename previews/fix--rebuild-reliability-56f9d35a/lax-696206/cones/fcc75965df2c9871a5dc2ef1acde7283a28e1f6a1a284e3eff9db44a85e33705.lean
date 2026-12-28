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

/-- The automaton over the letters `0, …, n - 1` described by a code. With `k` rows in the
table, its states are `0, …, k`. The entry for the state `q` and the letter `a`, or `k` if it
is missing, is cut off at `k` (`Fin.clamp x k` is the minimum of `x` and `k`). -/
def AutomatonCode.toDFA (c : AutomatonCode) (n : ℕ) : DFA (Fin n) (Fin (c.table.length + 1)) where
  step q a := Fin.clamp ((c.table.getD q []).getD a c.table.length) c.table.length
  start := 0
  accept := {q | (q : ℕ) ∈ c.accepting}

end Lax696206.StreamabilityProblem
end
