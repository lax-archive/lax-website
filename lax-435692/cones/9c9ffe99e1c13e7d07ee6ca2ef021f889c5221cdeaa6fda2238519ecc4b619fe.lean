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

variable {n d : ℕ}

def Solves (A : Matrices n d) (x : Fin n → ℝ → ℝ) : Prop :=
  (∀ i, AnalyticAt ℝ (x i) 0) ∧ ∀ i, ∀ᶠ t in 𝓝 (0:ℝ),
    deriv (x i) t = ∑ j : Fin (d+1), ∑ l, A j i l * (t^j.val * x l t)

axiom recurrence {A : Matrices n d} {x : Fin n → ℝ → ℝ} (h : Solves A x) (k : ℕ) (i : Fin n) :
    iteratedDeriv (k+1) (x i) 0 = ∑ j : Fin (d+1), ∑ l,
      A j i l * (k.descFactorial j.val * iteratedDeriv (k-j.val) (x l) 0)

end Lax435692.Taylor
end
