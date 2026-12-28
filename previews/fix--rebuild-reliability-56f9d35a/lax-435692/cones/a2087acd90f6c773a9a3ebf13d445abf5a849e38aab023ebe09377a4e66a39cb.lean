-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Calculus.LocalExtr.Rolle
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

axiom remainder (hf : DerivativesOn F m (Icc a b))
    (hx : InInterval (Icc a b) xs) (hz : Vanishes F xs) (hl : m ≤ xs.length)
    {M : ℝ} (hM : ∀ t ∈ Icc a b, |F m t| ≤ M) (t : ℝ) (ht : t ∈ Icc a b) :
    |F 0 t| ≤ M * (b-a)^m / m.factorial

end Lax435692.Hermite
end
