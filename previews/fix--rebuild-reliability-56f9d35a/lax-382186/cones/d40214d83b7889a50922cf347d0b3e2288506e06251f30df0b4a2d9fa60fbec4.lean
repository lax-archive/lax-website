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

/-- A pattern graph with a label `label l` on a vertex for each label name
`l : L`. -/
structure LabelledPattern (L : Type) extends Pattern where
  /-- The vertex carrying the label `l`. -/
  label : L → V

namespace Pattern

end Pattern

namespace LabelledPattern

variable {L : Type}

/-- Two labelled pattern graphs with the same label names are isomorphic if
a bijection of their vertices maps the edge multiset of the first onto that
of the second and the vertex labelled `l` to the vertex labelled `l`. -/
def Isomorphic (F F' : LabelledPattern L) : Prop :=
  ∃ g : F.V ≃ F'.V,
    F.edges.map (Sym2.map g) = F'.edges ∧ ∀ l, g (F.label l) = F'.label l

end LabelledPattern

end Lax382186.Patterns
end
