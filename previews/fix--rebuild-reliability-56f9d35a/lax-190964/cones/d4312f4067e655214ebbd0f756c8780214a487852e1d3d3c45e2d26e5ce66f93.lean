-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Finprod
import Mathlib.Algebra.Ring.Defs
import Mathlib.Algebra.Ring.Hom.Defs
import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Connectivity.Connected
import Mathlib.Data.Finite.Sum
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Sym.Sym2
import Mathlib.Order.BooleanAlgebra.Basic
import Mathlib.Order.Lattice.Nat
import Mathlib.Order.Nat

-- Lax190964.LatticeSemirings
section
namespace Lax190964.LatticeSemirings

/-- The semiring `(L, ⊔, ⊓, ⊥, ⊤)` of a bounded distributive lattice `L`. -/
def LatticeSemiring (L : Type) : Type := L

namespace LatticeSemiring

variable {L : Type} [DistribLattice L] [BoundedOrder L]

instance : Zero (LatticeSemiring L) := ⟨(⊥ : L)⟩

instance : One (LatticeSemiring L) := ⟨(⊤ : L)⟩

instance : Add (LatticeSemiring L) := ⟨fun a b => (a ⊔ b : L)⟩

instance : Mul (LatticeSemiring L) := ⟨fun a b => (a ⊓ b : L)⟩

instance : CommSemiring (LatticeSemiring L) where
  add_assoc := sup_assoc (α := L)
  zero_add := bot_sup_eq (α := L)
  add_zero := sup_bot_eq (α := L)
  add_comm := sup_comm (α := L)
  mul_assoc := inf_assoc (α := L)
  one_mul := top_inf_eq (α := L)
  mul_one := inf_top_eq (α := L)
  mul_comm := inf_comm (α := L)
  left_distrib := inf_sup_left (α := L)
  right_distrib := inf_sup_right (α := L)
  zero_mul := bot_inf_eq (α := L)
  mul_zero := inf_bot_eq (α := L)
  nsmul := nsmulRec

end LatticeSemiring

end Lax190964.LatticeSemirings
end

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

/-- The underlying simple graph: `u` and `v` are adjacent if they are
distinct and joined by at least one edge. -/
def underlying (F : Pattern) : SimpleGraph F.V :=
  SimpleGraph.fromRel fun u v => s(u, v) ∈ F.edges

/-- A pattern graph is connected if its underlying simple graph is. -/
def Connected (F : Pattern) : Prop :=
  F.underlying.Connected

end Pattern

namespace LabelledPattern

variable {L : Type}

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

/-- The image `h(G)` of an `S`-graph under a semiring homomorphism
`h : S → S'`: the same vertices, with `h` applied to every annotation. -/
def map {S' : Type} [CommSemiring S'] (h : S →+* S') (G : SGraph S) :
    SGraph S' where
  V := G.V
  π u v := h (G.π u v)
  symm u v := by rw [G.symm]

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

/-- The `S`-homomorphism count `hom_S(F, G)`. -/
noncomputable def hom (F : Pattern) (G : SGraph S) : S :=
  ∑ᶠ f : F.V → G.V, mapValue F G f

variable (S) in
/-- `G` and `H` are homomorphism indistinguishable over the class of pattern
graphs satisfying `P`. -/
def HomIndistinguishable (P : Pattern → Prop) (G H : SGraph S) : Prop :=
  ∀ F : Pattern, P F → hom F G = hom F H

variable (S) in
/-- `G ≡^S H`: equal `S`-homomorphism counts from all pattern graphs. -/
def HomEquiv (G H : SGraph S) : Prop :=
  HomIndistinguishable S (fun _ => True) G H

end Lax382186.HomomorphismCounts
end

-- Lax190964.GraphClasses
section
namespace Lax190964.GraphClasses

open Lax382186.SGraphs Lax382186.HomomorphismCounts

variable {S S' : Type} [CommSemiring S] [CommSemiring S']

/-- The image `h(𝒞) = {h(G) | G ∈ 𝒞}` of an `S`-class. -/
def image (h : S →+* S') (C : Set (SGraph S)) : Set (SGraph S') :=
  {G' | ∃ G ∈ C, G.map h = G'}

/-- `(𝒞, h)` satisfies the weak closure condition: `h(𝒞)` is closed under
`≡^{S'}`. -/
def WeakClosure (h : S →+* S') (C : Set (SGraph S)) : Prop :=
  ∀ G H : SGraph S', G ∈ image h C → HomEquiv S' G H → H ∈ image h C

/-- `(𝒞, h)` satisfies the strong closure condition: `𝒞` is closed under
`G ∼_h H :⟺ h(G) ≡^{S'} h(H)`. -/
def StrongClosure (h : S →+* S') (C : Set (SGraph S)) : Prop :=
  ∀ G H : SGraph S, G ∈ C → HomEquiv S' (G.map h) (H.map h) → H ∈ C

end Lax190964.GraphClasses
end

-- Lax190964.QueryAlgorithms
section
namespace Lax190964.QueryAlgorithms

open Lax382186.SGraphs Lax382186.Patterns Lax382186.HomomorphismCounts
  Lax190964.GraphClasses

/-- An `S`-query algorithm `(𝓕, X)` with `k > 0` connected patterns. -/
structure QueryAlgorithm (S : Type) [CommSemiring S] where
  /-- The number of patterns. -/
  k : ℕ
  /-- There is at least one pattern. -/
  pos : 0 < k
  /-- The patterns `F₁, …, F_k`. -/
  F : Fin k → Pattern
  /-- Every pattern is connected. -/
  connected : ∀ i, (F i).Connected
  /-- The accepted tuples of homomorphism counts. -/
  X : Set (Fin k → S)

namespace QueryAlgorithm

variable {S S' : Type} [CommSemiring S] [CommSemiring S']

/-- `hom_S(𝓕, G) = (hom_S(F₁, G), …, hom_S(F_k, G))`. -/
noncomputable def counts (A : QueryAlgorithm S) (G : SGraph S) : Fin A.k → S :=
  fun i => hom (A.F i) G

/-- The class recognised by `A`: all `G` with `hom_S(𝓕, G) ∈ X`. -/
def Class (A : QueryAlgorithm S) : Set (SGraph S) :=
  {G | A.counts G ∈ A.X}

end QueryAlgorithm

end Lax190964.QueryAlgorithms
end

-- Lax190964.StrongClosureCharacterisation
section
namespace Lax190964.StrongClosureCharacterisation

open Lax382186.SGraphs Lax382186.Patterns Lax382186.HomomorphismCounts
  Lax190964.LatticeSemirings Lax190964.GraphClasses Lax190964.QueryAlgorithms

/-- The weak closure condition does not imply the strong one, already for
lattice semirings and classes recognised by query algorithms. -/
axiom exists_weakClosure_not_strongClosure :
    ∃ (L L' : Type) (_ : DistribLattice L) (_ : BoundedOrder L) (_ : Nontrivial L)
      (_ : DistribLattice L') (_ : BoundedOrder L') (_ : Nontrivial L')
      (h : LatticeSemiring L →+* LatticeSemiring L')
      (A : QueryAlgorithm (LatticeSemiring L)),
      Function.Surjective h ∧ WeakClosure h A.Class ∧ ¬ StrongClosure h A.Class

end Lax190964.StrongClosureCharacterisation
end
