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

/-- On the left, `some e` is an action and `none` is the extra vertex.
On the right, a path tag and a zero-based position name a path vertex. -/
abbrev Vertex (G : Input) := Option (Arc G) ⊕ (Path G × Fin 68)

def attached (G : Input) : Path G → Option (Arc G) → Prop
  | .inl (e, f), some x => x = e ∨ x = f
  | .inr (.inl v), some x => x.1 = v
  | .inr (.inr (.inl (e, _))), some x => x = e
  | .inr (.inr (.inr _)), none => True
  | _, _ => False

/-- The path set before the private corrections. -/
def basic (G : Input) : Path G → Prop
  | .inl (e, f) => G.arc e.1 e.2 ∧ G.arc f.1 f.2 ∧ e.2 = f.1
  | .inr (.inl v) => (∃ u, G.arc u v) ∧ ∃ w, G.arc v w
  | _ => False

/-- One orientation suffices for each edge. The graph constructor takes
the symmetric closure and excludes self-loops. -/
def link (G : Input) (a : Arc G) : Vertex G → Vertex G → Prop
  | .inl (some e), .inl (some f) => e.1 = f.1 ∨ e.2 = f.2
  | .inl none, .inl (some e) => e = a
  | .inr (i, _), .inl t => attached G i t
  | .inr (i, k), .inr (j, l) => i = j ∧ k.val + 1 = l.val
  | _, _ => False

end Lax366914.Construction
end
