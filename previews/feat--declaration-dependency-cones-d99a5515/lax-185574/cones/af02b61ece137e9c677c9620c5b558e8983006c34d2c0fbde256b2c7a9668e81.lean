-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.ModelTheory.Graph
import Mathlib.ModelTheory.Semantics

-- Lax185574.PhiPsiPatterns
section
namespace Lax185574.PhiPsiPatterns

open FirstOrder FirstOrder.Language

universe u

variable {V : Type u}

/-- `G ⊨ φ(ā, c)` for a formula `φ(x̄, z)` of the language of graphs. -/
def Holds (G : SimpleGraph V) {p : ℕ}
    (φ : Language.graph.Formula (Fin p ⊕ Fin 1)) (a : Fin p → V) (c : V) :
    Prop :=
  @Formula.Realize Language.graph V G.structure _ φ (Sum.elim a ![c])

/-- The tuples `a i`, `b j` and the vertices `c i j` form a
`(φ, ψ)`-pattern of order `s × t` in `G`. -/
def IsPattern (G : SimpleGraph V) {p p' : ℕ}
    (φ : Language.graph.Formula (Fin p ⊕ Fin 1))
    (ψ : Language.graph.Formula (Fin p' ⊕ Fin 1)) {s t : ℕ}
    (a : Fin s → Fin p → V) (b : Fin t → Fin p' → V) (c : Fin s → Fin t → V) :
    Prop :=
  ∀ i j,
    (Holds G φ (a i) (c i j) ∧ ∀ i', i < i' → ¬ Holds G φ (a i') (c i j)) ∧
    (Holds G ψ (b j) (c i j) ∧ ∀ j', j < j' → ¬ Holds G ψ (b j') (c i j))

/-- `G` contains a `(φ, ψ)`-pattern of order `s × t`. -/
def HasPattern (G : SimpleGraph V) {p p' : ℕ}
    (φ : Language.graph.Formula (Fin p ⊕ Fin 1))
    (ψ : Language.graph.Formula (Fin p' ⊕ Fin 1)) (s t : ℕ) : Prop :=
  ∃ (a : Fin s → Fin p → V) (b : Fin t → Fin p' → V) (c : Fin s → Fin t → V),
    IsPattern G φ ψ a b c

end Lax185574.PhiPsiPatterns
end

-- Lax185574.PhiPatterns
section
namespace Lax185574.PhiPatterns

open FirstOrder FirstOrder.Language

open Lax185574.PhiPsiPatterns

universe u

variable {V : Type u}

/-- The formula `E(y, z)`. -/
def edgeFormula : Language.graph.Formula (Fin 1 ⊕ Fin 1) :=
  Relations.formula₂ Language.adj (Term.var (Sum.inl 0)) (Term.var (Sum.inr 0))

/-- `G` contains a `φ`-pattern of order `s × t`: a `(φ, E)`-pattern or a
`(φ, ¬E)`-pattern. -/
def HasPhiPattern (G : SimpleGraph V) {p : ℕ}
    (φ : Language.graph.Formula (Fin p ⊕ Fin 1)) (s t : ℕ) : Prop :=
  HasPattern G φ edgeFormula s t ∨ HasPattern G φ edgeFormula.not s t

end Lax185574.PhiPatterns
end
