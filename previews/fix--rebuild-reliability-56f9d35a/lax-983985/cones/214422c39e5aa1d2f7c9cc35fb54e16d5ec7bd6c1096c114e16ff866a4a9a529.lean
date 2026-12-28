-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Data.Fintype.Pi

-- Lax983985.Choices
section
open Finset

open scoped Classical

noncomputable section

namespace Lax983985.Choices

variable {I : Type} {Q : I → Type}

variable [Fintype I] [∀ i, Fintype (Q i)]

def mass (p : (i : I) → Q i → ℝ) (x : (i : I) → Q i) :=
  ∏ i, p i (x i)

def prob (p : (i : I) → Q i → ℝ) (A : (∀ i, Q i) → Prop) :=
  ∑ x, if A x then mass p x else 0

end Lax983985.Choices

end
end
