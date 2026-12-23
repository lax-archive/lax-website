-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Finprod
import Mathlib.Algebra.Ring.Hom.Defs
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

-- Lax382186.SGraphs
section
namespace Lax382186.SGraphs

/-- An `S`-graph: a non-empty finite vertex type with a symmetric
`S`-valued edge valuation. -/
structure SGraph (S : Type) [CommSemiring S] where
  /-- The vertices. -/
  V : Type
  /-- There are finitely many vertices. -/
  [finite : Finite V]
  /-- There is at least one vertex. -/
  [nonempty : Nonempty V]
  /-- The annotation `π u v` of the (possible) edge between `u` and `v`. -/
  π : V → V → S
  /-- The annotation is symmetric. -/
  symm : ∀ u v, π u v = π v u

attribute [instance] SGraph.finite SGraph.nonempty

namespace SGraph

variable {S : Type} [CommSemiring S]

/-- The annotation of an unordered pair `{u, v}` of vertices. -/
def weight (G : SGraph S) : Sym2 G.V → S :=
  Sym2.lift ⟨G.π, G.symm⟩

end SGraph

end Lax382186.SGraphs
end

-- Lax382186.HomomorphismCounts
section
namespace Lax382186.HomomorphismCounts

open Lax382186.SGraphs Lax382186.Patterns

variable {S : Type} [CommSemiring S]

/-- The value `∏_{uv ∈ E(F)} π_G(f u, f v)` of a map `f : V(F) → V(G)`. -/
def mapValue (F : Pattern) (G : SGraph S) (f : F.V → G.V) : S :=
  (F.edges.map fun e => G.weight (Sym2.map f e)).prod

/-- The labelled `S`-homomorphism count `hom_S(F[ā], G[b̄])`: only maps
sending the vertex labelled `l` to `b l`, for every label `l`, are
counted. -/
noncomputable def homLabelled {L : Type} (F : LabelledPattern L) (G : SGraph S)
    (b : L → G.V) : S :=
  ∑ᶠ (f : F.V → G.V) (_ : ∀ l, f (F.label l) = b l), mapValue F.toPattern G f

end Lax382186.HomomorphismCounts
end

-- Lax382186.GluingProducts
section
namespace Lax382186.GluingProducts

open Lax382186.SGraphs Lax382186.Patterns Lax382186.HomomorphismCounts

/-- The labelled count of a gluing product is the product of the labelled
counts. -/
axiom homLabelled_glue {S : Type} [CommSemiring S] {L : Type}
    (F₁ F₂ : LabelledPattern L) (G : SGraph S) (b : L → G.V) :
    homLabelled F₁ G b * homLabelled F₂ G b = homLabelled (F₁.glue F₂) G b

end Lax382186.GluingProducts
end
