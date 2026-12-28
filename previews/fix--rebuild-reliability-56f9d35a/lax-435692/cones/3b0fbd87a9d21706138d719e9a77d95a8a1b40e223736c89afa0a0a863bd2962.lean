-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Analytic.Order
import Mathlib.Analysis.Calculus.IteratedDeriv.FaaDiBruno
import Mathlib.Data.Fin.Tuple.Basic

-- Lax435692.Taylor
section
namespace Lax435692.Taylor

open Filter

open scoped Topology

abbrev State (n d : ℕ) := ℝ × (Fin (d+1) → Fin n → ℝ)

variable {n d : ℕ}

noncomputable def initial (d : ℕ) (x : Fin n → ℝ → ℝ) : State n d :=
  (0, fun j i => if j.val = 0 then x i 0 else 0)

end Lax435692.Taylor
end
