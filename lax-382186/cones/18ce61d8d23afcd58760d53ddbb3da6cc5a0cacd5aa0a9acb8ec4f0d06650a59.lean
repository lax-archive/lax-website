-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Connectivity.Connected
import Mathlib.Data.Finite.Sum
import Mathlib.Data.Fintype.Card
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

/-- An unlabelled pattern graph, viewed as a labelled pattern graph with no
labels. -/
def unlabelled (F : Pattern) : LabelledPattern Empty where
  toPattern := F
  label := Empty.elim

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

/-- Remove one label: the pattern graph labelled by `Option L` loses the
label `none` and keeps the labels `some l`, now called `l`. -/
def forget (F : LabelledPattern (Option L)) : LabelledPattern L where
  toPattern := F.toPattern
  label l := F.label (some l)

/-- Two labelled pattern graphs with the same label names are isomorphic if
a bijection of their vertices maps the edge multiset of the first onto that
of the second and the vertex labelled `l` to the vertex labelled `l`. -/
def Isomorphic (F F' : LabelledPattern L) : Prop :=
  ∃ g : F.V ≃ F'.V,
    F.edges.map (Sym2.map g) = F'.edges ∧ ∀ l, g (F.label l) = F'.label l

end LabelledPattern

end Lax382186.Patterns
end

-- Lax382186.ConstructionTrees
section
namespace Lax382186.ConstructionTrees

open Lax382186.Patterns

/-- `Constructible k q F`: the `L`-labelled pattern graph `F` has a
`k`-construction tree of elimination depth at most `q`. -/
inductive Constructible (k : ℕ) : ℕ → {L : Type} → LabelledPattern L → Prop
  /-- A leaf: at most `k` labels, and every vertex carries a label. -/
  | leaf {q : ℕ} {L : Type} [Fintype L] (F : LabelledPattern L)
      (card_le : Fintype.card L ≤ k) (surj : Function.Surjective F.label) :
      Constructible k q F
  /-- A product node: the gluing product of two constructible pattern graphs
  with the same labels. -/
  | glue {q : ℕ} {L : Type} {F₁ F₂ : LabelledPattern L} :
      Constructible k q F₁ → Constructible k q F₂ → Constructible k q (F₁.glue F₂)
  /-- An elimination node: one label is removed, and the elimination depth
  grows by one. -/
  | forget {q : ℕ} {L : Type} {F : LabelledPattern (Option L)} :
      Constructible k q F → Constructible k (q + 1) F.forget
  /-- An extension (a product with a leaf of isolated labelled vertices,
  possibly renaming labels): `F'` arises from `F` by renaming the labels
  along the injective map `e` and adding fresh isolated vertices that carry
  exactly the new labels, of which there may be at most `k` in total. -/
  | extend {q : ℕ} {L L' : Type} [Fintype L'] {F : LabelledPattern L}
      (F' : LabelledPattern L') (e : L → L') (j : F.V → F'.V)
      (card_le : Fintype.card L' ≤ k) (he : Function.Injective e)
      (hj : Function.Injective j)
      (edges_eq : F'.edges = F.edges.map (Sym2.map j))
      (label_comp : ∀ l, F'.label (e l) = j (F.label l))
      (new_labelled : ∀ v, v ∉ Set.range j → ∃ l, l ∉ Set.range e ∧ F'.label l = v)
      (new_fresh : ∀ l, l ∉ Set.range e → F'.label l ∉ Set.range j) :
      Constructible k q F → Constructible k q F'
  /-- Constructibility does not depend on the names of the vertices. -/
  | iso {q : ℕ} {L : Type} {F F' : LabelledPattern L} :
      F.Isomorphic F' → Constructible k q F → Constructible k q F'

/-- The class `T^k_q` of `(k, q)`-constructible (unlabelled) pattern
graphs. -/
def InT (k q : ℕ) (F : Pattern) : Prop :=
  Constructible k q F.unlabelled

end Lax382186.ConstructionTrees
end
