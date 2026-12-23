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

/-- The relation identifying, for each label `l`, the vertex labelled `l`
in `F₁` with the vertex labelled `l` in `F₂`. -/
def GlueRel (F₁ F₂ : LabelledPattern L) : F₁.V ⊕ F₂.V → F₁.V ⊕ F₂.V → Prop :=
  fun x y => ∃ l, x = .inl (F₁.label l) ∧ y = .inr (F₂.label l)

/-- The gluing product `F₁[ā] · F₂[ā]`: the disjoint union of `F₁` and
`F₂` with the two vertices carrying each label identified. -/
def glue (F₁ F₂ : LabelledPattern L) : LabelledPattern L where
  V := Quot (GlueRel F₁ F₂)
  nonempty := (inferInstance : Nonempty (F₁.V ⊕ F₂.V)).map (Quot.mk _)
  edges :=
    F₁.edges.map (Sym2.map (Quot.mk _ ∘ Sum.inl)) +
      F₂.edges.map (Sym2.map (Quot.mk _ ∘ Sum.inr))
  label l := Quot.mk _ (.inl (F₁.label l))

end LabelledPattern

end Lax382186.Patterns
end
