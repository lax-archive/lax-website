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

abbrev Matrices (n d : ℕ) := Fin (d+1) → Fin n → Fin n → ℝ

abbrev State (n d : ℕ) := ℝ × (Fin (d+1) → Fin n → ℝ)

variable {n d : ℕ}

noncomputable def step (A : Matrices n d) (u : State n d) : State n d :=
  (u.1+1, Fin.cons (fun i => ∑ j : Fin (d+1), ∑ l, A j i l *
    ((descPochhammer ℝ j.val).eval u.1 * u.2 j l)) (fun j => u.2 j.castSucc))

end Lax435692.Taylor
end
