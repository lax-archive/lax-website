-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Connectivity.Connected
import Mathlib.Data.Finite.Sum
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Sym.Sym2
import Mathlib.Order.Lattice.Nat

-- Lax382186.Patterns
section
namespace Lax382186.Patterns

/-- A pattern graph: a non-empty finite multigraph, possibly with loops. -/
structure Pattern where
  /-- The vertices. -/
  V : Type
  /-- There are finitely many vertices. -/
  [finite : Finite V]
  /-- There is at least one vertex. -/
  [nonempty : Nonempty V]
  /-- The edges, a finite multiset of unordered pairs; `s(v, v)` is a
  loop. -/
  edges : Multiset (Sym2 V)

attribute [instance] Pattern.finite Pattern.nonempty

namespace Pattern

end Pattern

namespace LabelledPattern

variable {L : Type}

end LabelledPattern

end Lax382186.Patterns
end

-- Lax190964.PatternHomomorphisms
section
namespace Lax190964.PatternHomomorphisms

open Lax382186.Patterns

/-- `F` maps homomorphically into `F'`. -/
def MapsInto (F F' : Pattern) : Prop :=
  ∃ g : F.V → F'.V, ∀ e ∈ F.edges, Sym2.map g e ∈ F'.edges

end Lax190964.PatternHomomorphisms
end
