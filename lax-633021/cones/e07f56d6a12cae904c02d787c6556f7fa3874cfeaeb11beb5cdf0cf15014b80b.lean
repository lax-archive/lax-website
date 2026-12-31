-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.Log.Base
import Mathlib.Analysis.SpecialFunctions.Log.NegMulLog
import Mathlib.Combinatorics.SimpleGraph.Basic

-- Lax633021.Entropy
section
namespace Lax633021.Entropy

/-- Entropy measured with natural logarithms. -/
noncomputable def naturalEntropy {n : ℕ} (π : Fin n → ℝ) : ℝ :=
  ∑ v, Real.negMulLog (π v)

/-- Shannon entropy in bits. -/
noncomputable def entropy {n : ℕ} (π : Fin n → ℝ) : ℝ :=
  naturalEntropy π / Real.log 2

/-- Total product probability of ordered adjacent vertex pairs. -/
noncomputable def adjacencyMass {n : ℕ} (G : SimpleGraph (Fin n))
    [DecidableRel G.Adj] (π : Fin n → ℝ) : ℝ :=
  ∑ u, ∑ v, if G.Adj u v then π u * π v else 0

/-- Sum of endpoint-cost products over unordered edges. -/
noncomputable def edgeCost {n : ℕ} (G : SimpleGraph (Fin n))
    [DecidableRel G.Adj] (x : Fin n → ℝ) : ℝ :=
  adjacencyMass G x / 2

end Lax633021.Entropy
end

-- Lax633021.WeightedEntropy
section
namespace Lax633021.WeightedEntropy

open Lax633021.Entropy

noncomputable def edgeProbability {n : ℕ} (G : SimpleGraph (Fin n)) [DecidableRel G.Adj]
    (q : Fin n → Fin n → ℝ) : ℝ :=
  ∑ v, ∑ u, if G.Adj u v then q u v else 0

end Lax633021.WeightedEntropy
end

-- Lax633021.WeightedConditioning
section
namespace Lax633021.WeightedConditioning

open Lax633021.Entropy WeightedEntropy

variable {n : ℕ}

noncomputable def costs (ω : Fin n → ℝ) (η : Finset (Fin n) → ℝ)
    (D : Finset (Fin n)) (v : Fin n) : ℝ :=
  ω v * η (insert v D) / η D

noncomputable def joint (ω : Fin n → ℝ) (η : Finset (Fin n) → ℝ)
    (κ : ℝ) (D : Finset (Fin n)) (u v : Fin n) : ℝ :=
  ω u * ω v * η (insert u (insert v D)) / (κ ^ 2 * η D)

def CanCondition : Prop :=
  ∀ {n : ℕ} (G : SimpleGraph (Fin n)) [DecidableRel G.Adj]
    (r p s : ℕ) (κ : ℝ) (ω : Fin n → ℝ) (η : Finset (Fin n) → ℝ),
    2 ≤ p → 2 * (p : ℝ) * Real.logb 2 n ≤ s → 4 * (r + 1 : ℝ) * p < κ →
    (∀ v, 0 < ω v ∧ ω v ≤ 1) → η ∅ = 1 →
    (∀ D : Finset (Fin n), D.card ≤ s + 2 → 0 ≤ η D) →
    (∀ D : Finset (Fin n), D.card ≤ s + 1 → ∀ v, η (insert v D) ≤ η D) →
    (∀ D : Finset (Fin n), D.card ≤ s + 1 → (∑ v, ω v * η (insert v D)) = κ * η D) →
    (∀ D : Finset (Fin n), D.card ≤ s → 0 < η D → edgeProbability G (joint ω η κ D) ≤ 2 * r / κ) →
    ∃ D : Finset (Fin n), D.card ≤ s ∧ 0 < η D ∧
      (∀ v, 0 ≤ costs ω η D v ∧ costs ω η D v ≤ 1) ∧
      (∑ v, costs ω η D v) = κ ∧ edgeCost G (costs ω η D) ≤ κ ^ 2 / p

axiom condition : CanCondition

end Lax633021.WeightedConditioning
end
