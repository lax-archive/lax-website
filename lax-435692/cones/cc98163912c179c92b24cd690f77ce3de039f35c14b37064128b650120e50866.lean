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

def Small (m : ℕ) (c : ℕ → ℝ) (r : ℝ) : Prop :=
  ∑ i ∈ Finset.range m, c (i+1) * r^(i+1) / (i+1).factorial < 1

noncomputable def jetsOf (f : K → K) (j : ℕ) := iteratedDeriv j f

def ZerosLE (f : K → K) (U : Set K) (B : ℝ) : Prop :=
  ∀ s : Finset K, (s : Set K) ⊆ U →
    ((∑ z ∈ s, (analyticOrderAt f z).toNat : ℕ) : ℝ) ≤ B

/-- Lemma 2 (§2.1). W. J. Kim’s complex disconjugacy criterion. -/
axiom lemma_2_kim {m : ℕ} (hm : 0 < m) {U : Set ℂ} (ho : IsOpen U) (hv : Convex ℝ U)
    {r : ℝ} (hr : 0 ≤ r) (hd : ∀ z ∈ U, ∀ w ∈ U, dist z w ≤ r)
    {f : ℂ → ℂ} (hf : AnalyticOnNhd ℂ f U)
    {A : ℕ → ℂ → ℂ} {c : ℕ → ℝ} (ha : ∀ i < m, AnalyticOnNhd ℂ (A (i+1)) U)
    (he : Equation m (jetsOf f) A U) (hb : Bounded m A c U) (hs : Small m c r) :
    ZerosLE f U (m-1 : ℕ)

end Lax435692.ScalarEquation
end
