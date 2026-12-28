-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Algebra.Defs
import Mathlib.Algebra.BigOperators.Finprod
import Mathlib.Algebra.BigOperators.Group.Multiset.Basic
import Mathlib.Algebra.Ring.Defs
import Mathlib.Algebra.Ring.Hom.Defs
import Mathlib.Algebra.Ring.Rat
import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Connectivity.Connected
import Mathlib.Data.Finite.Sum
import Mathlib.Data.Finset.Basic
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

-- Lax382186.FirstOrderLogic
section
namespace Lax382186.FirstOrderLogic

open Lax382186.SGraphs

/-- Negation-free first-order formulas over `{E}` with equality and
disequality, in the variables `x₀, x₁, …`. -/
inductive Formula : Type
  /-- The relational atom `E xᵢ xⱼ`. -/
  | rel (i j : ℕ) : Formula
  /-- The equality atom `xᵢ = xⱼ`. -/
  | eq (i j : ℕ) : Formula
  /-- The disequality atom `xᵢ ≠ xⱼ`. -/
  | ne (i j : ℕ) : Formula
  /-- Conjunction `φ ∧ ψ`. -/
  | and (φ ψ : Formula) : Formula
  /-- Disjunction `φ ∨ ψ`. -/
  | or (φ ψ : Formula) : Formula
  /-- Existential quantification `∃ xᵢ φ`. -/
  | ex (i : ℕ) (φ : Formula) : Formula
  /-- Universal quantification `∀ xᵢ φ`. -/
  | all (i : ℕ) (φ : Formula) : Formula

namespace Formula

open Classical in
/-- The semiring semantics `π_G⟦φ⟧` of `φ` in the `S`-graph `G` under the
assignment `a` of vertices to variables. -/
noncomputable def eval {S : Type} [CommSemiring S] (G : SGraph S) :
    Formula → (ℕ → G.V) → S
  | rel i j, a => G.π (a i) (a j)
  | eq i j, a => if a i = a j then 1 else 0
  | ne i j, a => if a i = a j then 0 else 1
  | and φ ψ, a => eval G φ a * eval G ψ a
  | or φ ψ, a => eval G φ a + eval G ψ a
  | ex i φ, a => ∑ᶠ v : G.V, eval G φ (Function.update a i v)
  | all i φ, a => ∏ᶠ v : G.V, eval G φ (Function.update a i v)

/-- The free variables. -/
def freeVars : Formula → Finset ℕ
  | rel i j | eq i j | ne i j => {i, j}
  | and φ ψ | or φ ψ => freeVars φ ∪ freeVars ψ
  | ex i φ | all i φ => (freeVars φ).erase i

/-- All variables occurring in the formula, free or bound. -/
def vars : Formula → Finset ℕ
  | rel i j | eq i j | ne i j => {i, j}
  | and φ ψ | or φ ψ => vars φ ∪ vars ψ
  | ex i φ | all i φ => insert i (vars φ)

/-- The quantifier rank: the largest number of nested quantifiers. -/
def qr : Formula → ℕ
  | rel _ _ | eq _ _ | ne _ _ => 0
  | and φ ψ | or φ ψ => max (qr φ) (qr ψ)
  | ex _ φ | all _ φ => qr φ + 1

/-- A sentence has no free variables. -/
def IsSentence (φ : Formula) : Prop :=
  φ.freeVars = ∅

/-- The value `π_G⟦φ⟧ ∈ S` of a sentence `φ` (evaluated at an arbitrary
assignment, on which it does not depend). -/
noncomputable def value {S : Type} [CommSemiring S] (G : SGraph S) (φ : Formula) : S :=
  φ.eval G fun _ => Classical.arbitrary G.V

end Formula

end Lax382186.FirstOrderLogic
end

-- Lax382186.HomomorphismCounts
section
namespace Lax382186.HomomorphismCounts

open Lax382186.SGraphs Lax382186.Patterns

variable {S : Type} [CommSemiring S]

/-- The value `∏_{uv ∈ E(F)} π_G(f u, f v)` of a map `f : V(F) → V(G)`. -/
def mapValue (F : Pattern) (G : SGraph S) (f : F.V → G.V) : S :=
  (F.edges.map fun e => G.weight (Sym2.map f e)).prod

/-- The `S`-homomorphism count `hom_S(F, G)`. -/
noncomputable def hom (F : Pattern) (G : SGraph S) : S :=
  ∑ᶠ f : F.V → G.V, mapValue F G f

end Lax382186.HomomorphismCounts
end

-- Lax382186.SemiringProperties
section
namespace Lax382186.SemiringProperties

variable (S : Type) [CommSemiring S]

/-- The additive monoid of `S` is cancellative. -/
def Cancellative : Prop :=
  ∀ a b c : S, a + c = b + c → a = b

/-- The additive monoid of `S` is torsion-free. -/
def TorsionFree : Prop :=
  ∀ (n : ℕ) (a b : S), 0 < n → n • a = n • b → a = b

end Lax382186.SemiringProperties
end

-- Lax382186.FullLogicToHomCounts
section
namespace Lax382186.FullLogicToHomCounts

open Lax382186.SGraphs Lax382186.Patterns Lax382186.HomomorphismCounts
  Lax382186.FirstOrderLogic Lax382186.ConstructionTrees Lax382186.SemiringProperties

/-- On `S`-graphs with `n` vertices, a sentence of `FO^k_q` is, after
embedding into a `ℚ`-algebra, a `ℚ`-linear combination of homomorphism
counts from pattern graphs in `T^k_q`. -/
axiom exists_linear_combination {S : Type} [CommSemiring S] [Nontrivial S]
    (hc : Cancellative S) (ht : TorsionFree S)
    {A : Type} [CommRing A] [Algebra ℚ A] (ι : S →+* A) (hι : Function.Injective ι)
    (k q n : ℕ) (φ : Formula) (hs : φ.IsSentence) (hk : φ.vars.card ≤ k) (hq : φ.qr ≤ q) :
    ∃ (m : ℕ) (F : Fin m → Pattern) (α : Fin m → ℚ), (∀ i, InT k q (F i)) ∧
      ∀ G : SGraph S, Nat.card G.V = n → ∑ i, α i • ι (hom (F i) G) = ι (φ.value G)

end Lax382186.FullLogicToHomCounts
end
