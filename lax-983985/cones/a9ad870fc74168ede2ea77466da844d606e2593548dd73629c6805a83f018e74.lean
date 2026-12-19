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

def reads (S : Finset I) (A : (∀ i, Q i) → Prop) :=
  ∀ x y, (∀ i ∈ S, x i = y i) → (A x ↔ A y)

variable [Fintype I] [∀ i, Fintype (Q i)]

end Lax983985.Choices

end
end
