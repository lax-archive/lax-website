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

variable {a b : ℝ} {m : ℕ} {F : Jet} {xs : List ℝ}

end Lax435692.Hermite
end
