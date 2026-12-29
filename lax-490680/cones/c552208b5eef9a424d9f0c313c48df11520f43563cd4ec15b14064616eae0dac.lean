-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Real.Basic

-- Lax490680.Uniform
section
namespace Lax490680.Uniform
end Lax490680.Uniform
end

-- Lax490680.Failures
section
namespace Lax490680.Failures

open Finset Lax490680.Uniform

open scoped Classical

variable {Γ C : Type} [Fintype C] [DecidableEq C] [Fintype Γ]

def many (F : C → Γ → Prop) (h : ℕ) (g : C → Γ) : Prop :=
  h ≤ (univ.filter fun c => F c (g c)).card

end Lax490680.Failures
end
