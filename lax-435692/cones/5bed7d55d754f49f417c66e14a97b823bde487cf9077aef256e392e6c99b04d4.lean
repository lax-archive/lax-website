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

open Set

abbrev Jet := ℕ → ℝ → ℝ

def DerivativesOn (F : Jet) (m : ℕ) (I : Set ℝ) :=
  ∀ j < m, ∀ t ∈ I, HasDerivAt (F j) (F (j+1) t) t

def Vanishes (F : Jet) (xs : List ℝ) := ∀ x, ∀ j < xs.count x, F j x = 0

def InInterval (I : Set ℝ) (xs : List ℝ) := ∀ x ∈ xs, x ∈ I

variable {a b : ℝ} {m : ℕ} {F : Jet} {xs : List ℝ}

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

/-- Lemma 1 (§2.1). Real disconjugacy under condition (2.2). -/
axiom lemma_1_real_interval {m : ℕ} (hm : 0 < m) {a b : ℝ} (hab : a ≤ b)
    {F : Jet} (hf : DerivativesOn F m (Icc a b)) (hc : ContinuousOn (F m) (Icc a b))
    {A : ℕ → ℝ → ℝ} {c : ℕ → ℝ} (he : Equation m F A (Icc a b))
    (hb : Bounded m A c (Icc a b)) (hs : Small m c (b-a))
    {xs : List ℝ} (hx : InInterval (Icc a b) xs) (hz : Vanishes F xs) (hl : m ≤ xs.length) :
    ∀ x ∈ Icc a b, F 0 x = 0

end Lax435692.ScalarEquation
end
