-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Finprod
import Mathlib.Algebra.BigOperators.Group.Multiset.Basic
import Mathlib.Algebra.Ring.Defs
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

/-- A sentence has no free variables. -/
def IsSentence (φ : Formula) : Prop :=
  φ.freeVars = ∅

/-- Existential positive formulas: no universal quantifier and no
disequality. -/
def IsExistentialPositive : Formula → Prop
  | rel _ _ | eq _ _ => True
  | ne _ _ => False
  | and φ ψ | or φ ψ => IsExistentialPositive φ ∧ IsExistentialPositive ψ
  | ex _ φ => IsExistentialPositive φ
  | all _ _ => False

/-- The value `π_G⟦φ⟧ ∈ S` of a sentence `φ` (evaluated at an arbitrary
assignment, on which it does not depend). -/
noncomputable def value {S : Type} [CommSemiring S] (G : SGraph S) (φ : Formula) : S :=
  φ.eval G fun _ => Classical.arbitrary G.V

end Formula

/-- `G ≡^S_𝓛 H`: every sentence of the fragment `𝓛` has the same value in
`G` and in `H`. -/
def LogicallyEquivalent (S : Type) [CommSemiring S] (𝓛 : Formula → Prop)
    (G H : SGraph S) : Prop :=
  ∀ φ : Formula, φ.IsSentence → 𝓛 φ → φ.value G = φ.value H

end Lax382186.FirstOrderLogic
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

-- Lax382186.IsomorphismVsEquivalence
section
namespace Lax382186.IsomorphismVsEquivalence

open Lax382186.SGraphs Lax382186.FirstOrderLogic Lax382186.SemiringProperties

variable {S : Type} [CommSemiring S] [Nontrivial S]

/-- Item 2. -/
axiom existentialPositive_equivalent_iff_isomorphic :
    (∀ G H : SGraph S,
      LogicallyEquivalent S (fun φ => φ.IsExistentialPositive) G H ↔ G.Isomorphic H) ↔
      MultisetPowerSumProperty S

end Lax382186.IsomorphismVsEquivalence
end
