-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Polynomial.Roots
import Mathlib.Data.Real.Basic
import Mathlib.FieldTheory.Finite.Basic

-- Lax641446.LineSupport
section
namespace Lax641446.LineSupport

variable {K V : Type} [Field K] [Fintype K] [AddCommGroup V] [Fintype V] [Module K V]

noncomputable section

open scoped Classical

def support (f : V → K) : Finset V := Finset.univ.filter (fun x => f x ≠ 0)

end

end Lax641446.LineSupport
end
