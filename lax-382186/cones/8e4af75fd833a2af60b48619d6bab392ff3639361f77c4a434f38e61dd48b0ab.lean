-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Finprod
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

/-- All variables occurring in the formula, free or bound. -/
def vars : CFormula → Finset ℕ
  | rel i j | eq i j => {i, j}
  | not φ => vars φ
  | and φ ψ => vars φ ∪ vars ψ
  | exGe _ i φ => insert i (vars φ)

/-- The quantifier rank. -/
def qr : CFormula → ℕ
  | rel _ _ | eq _ _ => 0
  | not φ => qr φ
  | and φ ψ => max (qr φ) (qr ψ)
  | exGe _ _ φ => qr φ + 1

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

/-- `G ≡^S_𝓛 H`: every sentence of the fragment `𝓛` has the same value in
`G` and in `H`. -/
def LogicallyEquivalent (S : Type) [CommSemiring S] (𝓛 : Formula → Prop)
    (G H : SGraph S) : Prop :=
  ∀ φ : Formula, φ.IsSentence → 𝓛 φ → φ.value G = φ.value H

end Lax382186.FirstOrderLogic
end

-- Lax382186.CountingLogicComparison
section
namespace Lax382186.CountingLogicComparison

open Lax382186.SGraphs Lax382186.CountingLogic Lax382186.FirstOrderLogic

/-- On `{0,1}`-annotated `ℕ`-graphs, `C^k`-equivalence is `FO^k`-equivalence
with `ℕ`-semantics, and `C_q`-equivalence is `FO_q`-equivalence with
`ℕ`-semantics. -/
axiom counting_iff_nat (G H : SGraph ℕ) (hG : ∀ u v, G.π u v ≤ 1)
    (hH : ∀ u v, H.π u v ≤ 1) :
    (∀ k : ℕ, CEquivalent (fun φ => φ.vars.card ≤ k) G H ↔
      LogicallyEquivalent ℕ (fun φ => φ.vars.card ≤ k) G H) ∧
    (∀ q : ℕ, CEquivalent (fun φ => φ.qr ≤ q) G H ↔
      LogicallyEquivalent ℕ (fun φ => φ.qr ≤ q) G H)

end Lax382186.CountingLogicComparison
end
