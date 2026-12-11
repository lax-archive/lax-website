-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Algebra.Basic
import Mathlib.Algebra.Module.Basic
import Mathlib.Algebra.Module.Pi
import Mathlib.Algebra.Module.Submodule.Basic
import Mathlib.Algebra.MvPolynomial.Basic
import Mathlib.Algebra.MvPolynomial.Eval
import Mathlib.Data.Fin.Basic
import Mathlib.Data.Finite.Defs
import Mathlib.Data.Finset.Basic
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.List.Basic
import Mathlib.Data.Multiset.Basic
import Mathlib.Data.Real.Basic

-- Lax619925.Series
section
namespace Lax619925.Series
end Lax619925.Series
end

-- Lax619925.Hadamard
section
namespace Lax619925.Hadamard
end Lax619925.Hadamard
end

-- Lax619925.Polyrec
section
namespace Lax619925.Polyrec

open Lax619925.Series Lax619925.Hadamard

/-- A multivariate sequence in `d` variables: a function `ℕ^d → ℚ`, represented
    as a function on the multi-index type `Fin d → ℕ`. -/
abbrev Seq (d : ℕ) := (Fin d → ℕ) → ℚ

/-- The shift of a multivariate sequence in the `j`-th coordinate:
    `(shift d j f) n = f (n + e_j)`, where `e_j` is the `j`-th unit vector.
    The shifts in different coordinates commute. -/
def shift (d : ℕ) (j : Fin d) (f : Seq d) : Seq d :=
  fun n => f (fun i => n i + if i = j then 1 else 0)

end Lax619925.Polyrec
end
