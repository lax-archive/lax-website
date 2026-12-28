-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Ring.Hom.Defs
import Mathlib.Data.Sym.Sym2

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
