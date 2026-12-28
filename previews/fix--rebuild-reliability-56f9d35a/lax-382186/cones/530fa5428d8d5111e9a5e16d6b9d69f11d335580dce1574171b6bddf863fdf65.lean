-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Algebra.Defs
import Mathlib.Algebra.BigOperators.Finprod
import Mathlib.Algebra.BigOperators.Group.Multiset.Basic
import Mathlib.Algebra.CharZero.Defs
import Mathlib.Algebra.Field.Defs
import Mathlib.Algebra.Ring.Defs
import Mathlib.Algebra.Ring.Hom.Defs
import Mathlib.Algebra.Ring.Rat
import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Connectivity.Connected
import Mathlib.Data.Finite.Sum
import Mathlib.Data.Finset.Basic
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Sym.Sym2
import Mathlib.Order.Lattice.Nat

-- Lax382186.Embeddings
section
namespace Lax382186.Embeddings

variable (S : Type) [CommSemiring S]

/-- `S` embeds into a field of characteristic `0`. -/
def EmbedsIntoCharZeroField : Prop :=
  ∃ (K : Type) (_ : Field K) (_ : CharZero K) (f : S →+* K), Function.Injective f

end Lax382186.Embeddings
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

/-- `G` and `H` are isomorphic: some bijection of the vertices preserves
all annotations. -/
def Isomorphic (G H : SGraph S) : Prop :=
  ∃ g : G.V ≃ H.V, ∀ u v, H.π (g u) (g v) = G.π u v

end SGraph

end Lax382186.SGraphs
end

-- Lax382186.FirstOrderLogic
section
namespace Lax382186.FirstOrderLogic
end Lax382186.FirstOrderLogic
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

end Pattern

namespace LabelledPattern

variable {L : Type}

end LabelledPattern

end Lax382186.Patterns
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

-- Lax382186.SemiringProperties
section
namespace Lax382186.SemiringProperties

variable (S : Type) [CommSemiring S]

/-- The multiset power sum property: any two distinct finite multisets of
elements of `S` differ in the sum of their `k`-th powers for some `k`. -/
def MultisetPowerSumProperty : Prop :=
  ∀ A B : Multiset S, A ≠ B → ∃ k : ℕ, (A.map (· ^ k)).sum ≠ (B.map (· ^ k)).sum

end Lax382186.SemiringProperties
end

-- Lax382186.MainTheorem
section
namespace Lax382186.MainTheorem

open Lax382186.SGraphs Lax382186.HomomorphismCounts Lax382186.FirstOrderLogic
  Lax382186.SemiringProperties Lax382186.Embeddings

variable (S : Type) [CommSemiring S] [Nontrivial S]

/-- Item 4. -/
axiom isomorphism :
    ((∀ G H : SGraph S, HomEquiv S G H ↔ G.Isomorphic H) ↔ MultisetPowerSumProperty S) ∧
    (MultisetPowerSumProperty S ↔ EmbedsIntoCharZeroField S)

end Lax382186.MainTheorem
end
