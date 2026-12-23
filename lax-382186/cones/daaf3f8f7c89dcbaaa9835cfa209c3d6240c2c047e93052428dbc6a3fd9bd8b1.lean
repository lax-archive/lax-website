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

-- Lax183560.AncestorForest
section
namespace Lax183560.AncestorForest

/-- A strict ancestor relation of a rooted forest on `V`. -/
structure AncestorForest (V : Type) where
  ancestor : V → V → Prop
  transitive : IsTrans V ancestor
  irreflexive : Std.Irrefl ancestor
  ancestors_linearly_ordered : ∀ u v w : V,
    (ancestor u w ∧ ancestor v w) → (u = v ∨ ancestor u v ∨ ancestor v u)

end Lax183560.AncestorForest
end

-- Lax183560.TreeDepth
section
namespace Lax183560.TreeDepth

open Lax183560.AncestorForest

/-- `G` lies in the closure of a forest of vertex height at most `k`. -/
def HasTreedepthAtMost {V : Type} (G : SimpleGraph V) (k : ℕ) : Prop :=
  ∃ F : AncestorForest V,
    (∀ ⦃u v : V⦄, G.Adj u v → (F.ancestor u v ∨ F.ancestor v u)) ∧
    ∃ rank : V → Fin k,
      ∀ ⦃u v : V⦄, F.ancestor u v → rank u < rank v

/-- The minimum height of a rooted forest whose closure contains `G`. -/
noncomputable def treedepth {V : Type} [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) : ℕ :=
  sInf {k | HasTreedepthAtMost G k}

end Lax183560.TreeDepth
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

open Classical in
/-- The treedepth of a pattern graph, i.e. of its underlying simple
graph. -/
noncomputable def td (F : Pattern) : ℕ :=
  haveI := Fintype.ofFinite F.V
  Lax183560.TreeDepth.treedepth F.underlying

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
/-- `G ≡^S_{td k} H`: equal counts from all pattern graphs of treedepth at
most `k`. -/
def HomEquivTd (k : ℕ) (G H : SGraph S) : Prop :=
  HomIndistinguishable S (fun F => F.td ≤ k) G H

end Lax382186.HomomorphismCounts
end

-- Lax382186.ConnectedPatterns
section
namespace Lax382186.ConnectedPatterns

open Lax382186.SGraphs Lax382186.Patterns Lax382186.HomomorphismCounts

variable {S : Type} [CommSemiring S]

/-- The same with treedepth at most `k`. -/
axiom exists_connected_td (k : ℕ) (G H : SGraph S) (h : ¬ HomEquivTd S k G H) :
    ∃ F : Pattern, F.Connected ∧ F.td ≤ k ∧ hom F G ≠ hom F H

end Lax382186.ConnectedPatterns
end
