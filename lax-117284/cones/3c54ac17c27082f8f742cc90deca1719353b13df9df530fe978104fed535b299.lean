-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Nat.Lattice
import Mathlib.Order.Interval.Set.Basic

-- Lax117284.Scheduling
section
namespace Lax117284.Scheduling
end Lax117284.Scheduling
end

-- Lax117284.InstanceEncoding
section
namespace Lax117284.InstanceEncoding

open Lax117284.Scheduling

/-- The fairness parameter a word declares: its last entry. -/
def parameter (x : List ℕ) : ℕ := (x.getLast? ).getD 0

end Lax117284.InstanceEncoding
end
