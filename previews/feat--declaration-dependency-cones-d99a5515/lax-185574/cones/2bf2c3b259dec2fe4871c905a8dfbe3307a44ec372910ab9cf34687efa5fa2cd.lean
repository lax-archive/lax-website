-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Walk.Basic
import Mathlib.Logic.Equiv.Fin.Basic
import Mathlib.ModelTheory.Basic
import Mathlib.ModelTheory.Satisfiability

-- Lax185574.GaifmanGraph
section
namespace Lax185574
end Lax185574

namespace Lax185574.GaifmanGraph
end Lax185574.GaifmanGraph
end

-- Lax185574.LocalFormulas
section
namespace Lax185574.LocalFormulas.IsLocal
end Lax185574.LocalFormulas.IsLocal

namespace Lax185574.LocalFormulas

open FirstOrder FirstOrder.Language

universe u v w a

variable {L : Language.{u, v}}

/-- The formula `φ(x₁, …, x_j)` with each `xᵢ` replaced by the term
`t i`, as a subformula with `n` bound variables in scope. -/
def instantiate {β : Type*} {j n : ℕ} (φ : L.Formula (Fin j))
    (t : Fin j → L.Term (β ⊕ Fin n)) : L.BoundedFormula β n :=
  (φ.subst t).relabel id

end Lax185574.LocalFormulas
end
