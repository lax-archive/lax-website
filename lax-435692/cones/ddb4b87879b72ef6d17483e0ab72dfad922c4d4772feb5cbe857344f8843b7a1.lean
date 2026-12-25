-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Analytic.Order
import Mathlib.Analysis.Calculus.LocalExtr.Rolle
import Mathlib.Analysis.Complex.Basic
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

-- Lax435692.DiskZeros
section
namespace Lax435692.DiskZeros

open ScalarEquation Metric

def factor (m : ℕ) := 4 * m.factorial * 8^(m-1)

axiom disk {m : ℕ} (hm : 0 < m) {D M : ℝ} (hd : 0 < D) (hM : 0 < M) (he : D*M = 1/8)
    {t : ℂ} {f : ℂ → ℂ} (hf : AnalyticOnNhd ℂ f (ball t D)) {A : ℕ → ℂ → ℂ}
    (ho : Equation m (jetsOf f) A (ball t D)) (hb : Bounded m A (fun j => M^j) (ball t D)) :
    ZerosLE f (ball t (D/(8*factor m))) (m-1 : ℕ)

end Lax435692.DiskZeros
end
