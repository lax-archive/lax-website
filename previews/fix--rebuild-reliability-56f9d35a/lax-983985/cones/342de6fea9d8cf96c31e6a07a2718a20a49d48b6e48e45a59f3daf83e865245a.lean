-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.Exp

-- Lax983985.Flow
section
open Finset

open scoped Classical

noncomputable section

namespace Lax983985.Flow

variable {V E : Type} [Fintype E]

def div (s t : E → V) (l : E → ℝ) (v : V) :=
  ∑ e, l e * ((if s e = v then 1 else 0) - (if t e = v then 1 else 0))

def cut (s t : E → V) (J : E → ℝ) (f : V → ℝ) :=
  ∑ e, J e * (f (s e) - f (t e)) ^ 2

axiom cut_criterion :
    ∀ (V E : Type) [Fintype E] [Fintype V] (s t : E → V)
      (h : V → ℝ) (J : E → ℝ) (δ : ℝ), (∀ e, 0 ≤ J e) → 0 ≤ δ →
      ((∃ l, div s t l = h ∧ ∀ e, |l e| ≤ δ * J e) ↔
       ∀ f : V → ℝ, (∀ v, f v = 0 ∨ f v = 1) →
         |∑ v, h v * f v| ≤ δ * cut s t J f)

end Lax983985.Flow

end
end
