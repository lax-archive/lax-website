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
import Mathlib.Data.Nat.Cast.Basic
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

/-- The Boolean semiring `𝔹 = ({0, 1}, ∨, ∧, 0, 1)`. -/
abbrev Boolean : Type := LatticeSemiring Bool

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

-- Lax190964.BooleanToNatTransfer
section
namespace Lax190964.BooleanToNatTransfer

open Lax382186.SGraphs Lax382186.Patterns Lax382186.HomomorphismCounts
  Lax190964.LatticeSemirings

/-- Boolean graphs with equal `𝓕`-counts are homomorphically equivalent to
`{0,1}`-graphs with equal natural `𝓕`-counts. -/
axiom exists_nat_graphs {k : ℕ} (F : Fin k → Pattern) (hF : ∀ i, (F i).Connected)
    (G H : SGraph Boolean) (hGH : ∀ i, hom (F i) G = hom (F i) H) :
    ∃ G' H' : SGraph ℕ, (∀ u v, G'.π u v ≤ 1) ∧ (∀ u v, H'.π u v ≤ 1) ∧
      HomEquiv Boolean (G'.map (Nat.castRingHom Boolean)) G ∧
      HomEquiv Boolean (H'.map (Nat.castRingHom Boolean)) H ∧
      ∀ i, hom (F i) G' = hom (F i) H'

end Lax190964.BooleanToNatTransfer
end
