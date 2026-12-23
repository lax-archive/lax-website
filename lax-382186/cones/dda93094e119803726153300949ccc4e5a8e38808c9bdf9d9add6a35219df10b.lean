-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Ring.Hom.Defs
import Mathlib.Data.Finset.Basic
import Mathlib.Data.Sym.Sym2
import Mathlib.SetTheory.Cardinal.Finite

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

-- Lax382186.CountingLogic
section
namespace Lax382186.CountingLogic

open Lax382186.SGraphs

/-- Formulas of counting logic over `{E}` in the variables `x₀, x₁, …`. -/
inductive CFormula : Type
  /-- The relational atom `E xᵢ xⱼ`. -/
  | rel (i j : ℕ) : CFormula
  /-- The equality atom `xᵢ = xⱼ`. -/
  | eq (i j : ℕ) : CFormula
  /-- Negation `¬φ`. -/
  | not (φ : CFormula) : CFormula
  /-- Conjunction `φ ∧ ψ`. -/
  | and (φ ψ : CFormula) : CFormula
  /-- The counting quantifier `∃^{≥ n} xᵢ φ`. -/
  | exGe (n i : ℕ) (φ : CFormula) : CFormula

namespace CFormula

/-- `φ` holds in the classical graph underlying the `ℕ`-graph `G` under the
assignment `a`. -/
def Holds (G : SGraph ℕ) : CFormula → (ℕ → G.V) → Prop
  | rel i j, a => G.π (a i) (a j) ≠ 0
  | eq i j, a => a i = a j
  | not φ, a => ¬ Holds G φ a
  | and φ ψ, a => Holds G φ a ∧ Holds G ψ a
  | exGe n i φ, a => n ≤ Nat.card {v : G.V // Holds G φ (Function.update a i v)}

/-- The free variables. -/
def freeVars : CFormula → Finset ℕ
  | rel i j | eq i j => {i, j}
  | not φ => freeVars φ
  | and φ ψ => freeVars φ ∪ freeVars ψ
  | exGe _ i φ => (freeVars φ).erase i

/-- A sentence has no free variables. -/
def IsSentence (φ : CFormula) : Prop :=
  φ.freeVars = ∅

/-- The sentence `φ` holds in `G` (at an arbitrary assignment, on which it
does not depend). -/
def Models (G : SGraph ℕ) (φ : CFormula) : Prop :=
  φ.Holds G fun _ => Classical.arbitrary G.V

end CFormula

/-- `G ≡_𝓛 H`: `G` and `H` satisfy the same sentences of the fragment `𝓛`
of counting logic. -/
def CEquivalent (𝓛 : CFormula → Prop) (G H : SGraph ℕ) : Prop :=
  ∀ φ : CFormula, φ.IsSentence → 𝓛 φ → (φ.Models G ↔ φ.Models H)

end Lax382186.CountingLogic
end
