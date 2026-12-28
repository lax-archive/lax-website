-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Analytic.Order
import Mathlib.Analysis.Calculus.LocalExtr.Rolle
import Mathlib.Analysis.Convex.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Data.List.Sort

-- Lax435692.Hermite
section
namespace Lax435692.Hermite
end Lax435692.Hermite
end

-- Lax435692.ScalarEquation
section
namespace Lax435692.ScalarEquation

open Set Hermite

variable {K : Type*} [NontriviallyNormedField K]

def Equation (m : ℕ) (F : ℕ → K → K) (A : ℕ → K → K) (I : Set K) : Prop :=
  ∀ t ∈ I, F m t = ∑ i ∈ Finset.range m, A (i+1) t * F (m-(i+1)) t

def Bounded (m : ℕ) (A : ℕ → K → K) (c : ℕ → ℝ) (I : Set K) : Prop :=
  ∀ i < m, ∀ t ∈ I, ‖A (i+1) t‖ ≤ c (i+1)

noncomputable def jetsOf (f : K → K) (j : ℕ) := iteratedDeriv j f

def ZerosLE (f : K → K) (U : Set K) (B : ℝ) : Prop :=
  ∀ s : Finset K, (s : Set K) ⊆ U →
    ((∑ z ∈ s, (analyticOrderAt f z).toNat : ℕ) : ℝ) ≤ B

end Lax435692.ScalarEquation
end

-- Lax435692.Subdivision
section
namespace Lax435692.Subdivision

open ScalarEquation Set

/-- Corollary 1 (§2.1). Counting real zeros by subdivision. -/
axiom corollary_1_interval {m : ℕ} (hm : 0 < m) {a b : ℝ} (hab : a < b)
    {f : ℝ → ℝ} (hf : AnalyticOnNhd ℝ f (Icc a b))
    {A : ℕ → ℝ → ℝ} {C : ℝ} (hC : 1 ≤ C)
    (he : Equation m (jetsOf f) A (Icc a b)) (hb : Bounded m A (fun _ => C) (Icc a b)) :
    ZerosLE f (Icc a b) ((m-1 : ℕ) + m * (b-a) * C / Real.log 2)

end Lax435692.Subdivision
end
