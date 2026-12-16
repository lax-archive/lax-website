-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Convex.Segment
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Connectivity.Connected
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Prod
import Mathlib.Data.Fintype.Fin
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Real.Basic
import Mathlib.Order.ConditionallyCompleteLattice.Basic
import Mathlib.Order.Lattice.Nat

-- Lax434930.PolynomialTime
section
namespace Lax434930.PolynomialTime
end Lax434930.PolynomialTime
end

-- Lax366914.Geography
section
namespace Lax366914.Geography

open scoped Classical

open Lax434930.PolynomialTime

abbrev Edge (n : ℕ) := Fin n × Fin n

/-- Every outgoing branch carries its chosen arc. The children are indexed
by legal moves, so no arbitrary ordering of siblings enters tree equality. -/
inductive Tree (n : ℕ) where
  | leaf
  | node (moves : Finset (Edge n)) (child : (e : Edge n) → e ∈ moves → Tree n)

/-- A terminal node is always a leaf, regardless of unused rounds. -/
def Tree.branch {n : ℕ} (moves : Finset (Edge n)) (child : Edge n → Tree n) : Tree n :=
  if moves = ∅ then .leaf else .node moves (fun e _ => child e)

end Lax366914.Geography
end
