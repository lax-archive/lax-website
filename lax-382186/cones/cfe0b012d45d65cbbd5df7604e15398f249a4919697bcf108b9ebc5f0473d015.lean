-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Finprod
import Mathlib.Algebra.Ring.Hom.Defs
import Mathlib.Data.Finset.Basic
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

/-- The free variables. -/
def freeVars : Formula → Finset ℕ
  | rel i j | eq i j | ne i j => {i, j}
  | and φ ψ | or φ ψ => freeVars φ ∪ freeVars ψ
  | ex i φ | all i φ => (freeVars φ).erase i

/-- Primitive positive formulas: built from relational and equality atoms by
conjunction and existential quantification only. -/
def IsPrimitivePositive : Formula → Prop
  | rel _ _ | eq _ _ => True
  | ne _ _ => False
  | and φ ψ => IsPrimitivePositive φ ∧ IsPrimitivePositive ψ
  | or _ _ => False
  | ex _ φ => IsPrimitivePositive φ
  | all _ _ => False

end Formula

end Lax382186.FirstOrderLogic
end
