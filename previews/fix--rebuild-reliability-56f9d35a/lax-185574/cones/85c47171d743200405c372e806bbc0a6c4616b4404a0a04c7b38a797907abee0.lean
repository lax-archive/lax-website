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

end Lax185574.PhiPsiPatterns
end
