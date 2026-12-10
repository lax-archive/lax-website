-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.ModelTheory.Graph
import Mathlib.ModelTheory.Semantics

-- Lax185574.PhiPsiPatterns
section
namespace Lax185574
end Lax185574

namespace Lax185574.PhiPsiPatterns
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

end Lax185574.PhiPatterns
end
