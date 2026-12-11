-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Computability.DFA
import Mathlib.Data.Fintype.Basic

-- Lax314295.MSOLogic
section
namespace Lax314295.MSOLogic

namespace MSO

variable {A : Type}

end MSO

/-- Extend a valuation of the first-order variables `0, …, k-1` to all variables. -/
def extFO (k : ℕ) (fo : Fin k → ℕ) : ℕ → ℕ :=
  fun i => if h : i < k then fo ⟨i, h⟩ else 0

end Lax314295.MSOLogic
end
