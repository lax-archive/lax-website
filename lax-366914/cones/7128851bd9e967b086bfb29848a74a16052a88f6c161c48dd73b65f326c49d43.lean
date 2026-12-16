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

structure Input where
  n : ℕ
  arc : Fin n → Fin n → Prop
  start : Fin n

abbrev Edge (n : ℕ) := Fin n × Fin n

noncomputable def moves (G : Input) (v : Fin G.n) (seen : Finset (Fin G.n)) :
    Finset (Edge G.n) :=
  Finset.univ.filter fun e => e.1 = v ∧ G.arc e.1 e.2 ∧ e.2 ∉ seen

def WinningAfter (G : Input) : ℕ → Fin G.n → Finset (Fin G.n) → Prop
  | 0, _, _ => False
  | rounds + 1, v, seen =>
      ∃ e ∈ moves G v seen, ¬ WinningAfter G rounds e.2 (insert e.2 seen)

def Winning (G : Input) : Prop :=
  WinningAfter G G.n G.start {G.start}

end Lax366914.Geography
end
