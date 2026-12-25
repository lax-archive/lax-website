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

def Solves (A : Matrices n d) (x : Fin n → ℝ → ℝ) : Prop :=
  (∀ i, AnalyticAt ℝ (x i) 0) ∧ ∀ i, ∀ᶠ t in 𝓝 (0:ℝ),
    deriv (x i) t = ∑ j : Fin (d+1), ∑ l, A j i l * (t^j.val * x l t)

noncomputable def step (A : Matrices n d) (u : State n d) : State n d :=
  (u.1+1, Fin.cons (fun i => ∑ j : Fin (d+1), ∑ l, A j i l *
    ((descPochhammer ℝ j.val).eval u.1 * u.2 j l)) (fun j => u.2 j.castSucc))

noncomputable def initial (d : ℕ) (x : Fin n → ℝ → ℝ) : State n d :=
  (0, fun j i => if j.val = 0 then x i 0 else 0)

noncomputable def project (ξ : Fin n → ℝ) (u : State n d) :=
  ∑ i, ξ i * u.2 0 i

axiom orbit {A : Matrices n d} {x : Fin n → ℝ → ℝ} (h : Solves A x) (ξ : Fin n → ℝ) (k : ℕ) :
    project ξ ((step A)^[k] (initial d x)) =
      iteratedDeriv k (fun t => ∑ i, ξ i * x i t) 0

end Lax435692.Taylor
end
