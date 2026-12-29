-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Nat.Log
import Mathlib.Data.Real.Basic

-- Lax490680.Coding
section
namespace Lax490680.Coding
end Lax490680.Coding
end

-- Lax490680.Sampling
section
namespace Lax490680.Sampling

open Finset Lax490680.Coding

open scoped Classical

variable {I D : Type} [Fintype I] [Fintype D]

noncomputable def support (μ : I → ℝ) : Finset I := univ.filter (fun i => 0 < μ i)

end Lax490680.Sampling
end
