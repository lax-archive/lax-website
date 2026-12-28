-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Convex.Segment
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Connectivity.Connected
import Mathlib.Combinatorics.SimpleGraph.Maps
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Prod
import Mathlib.Data.Fintype.Fin
import Mathlib.Data.Fintype.Option
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sum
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

end Lax366914.Geography
end

-- Lax366914.Construction
section
namespace Lax366914.Construction

open Geography

open scoped Classical

/-- An ordered pair is an action precisely when it is an arc of the input. -/
abbrev Arc (G : Input) := Fin G.n × Fin G.n

/-- Tags in order are transition, reply, private and balancing. The two
Booleans in the last two alternatives select the weight, false for 4
and true for 8. A pair of opposite arcs gives two transition tags. -/
abbrev Path (G : Input) :=
  (Arc G × Arc G) ⊕ Fin G.n ⊕ (Arc G × Bool) ⊕ Bool

def label (color : Bool) : ℕ := if color then 8 else 4

def weight (G : Input) (c : Fin G.n → Bool) : Path G → ℕ
  | .inl (e, _) => label (c e.2)
  | .inr (.inl v) => label (!(c v))
  | .inr (.inr (.inl (_, b))) => label b
  | .inr (.inr (.inr b)) => label b

/-- XOR is parity in each of the two weight classes. Each path is
counted once, regardless of the number of attachments. -/
noncomputable def total (G : Input) (c : Fin G.n → Bool) (S : Finset (Path G)) : ℕ :=
  4 * ((S.filter (fun i => weight G c i = 4)).card % 2) +
  8 * ((S.filter (fun i => weight G c i = 8)).card % 2)

end Lax366914.Construction
end
