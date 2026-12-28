-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Module.Basic
import Mathlib.Algebra.Module.Pi
import Mathlib.Algebra.Module.Submodule.Basic
import Mathlib.Algebra.MvPolynomial.Basic
import Mathlib.Algebra.MvPolynomial.Eval
import Mathlib.Data.Fin.Basic
import Mathlib.Data.Finite.Defs
import Mathlib.Data.Finset.Basic
import Mathlib.Data.Finsupp.Basic
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.List.Basic
import Mathlib.Data.Multiset.Basic
import Mathlib.Data.Nat.Choose.Basic
import Mathlib.Data.Real.Basic

-- Lax619925.Series
section
namespace Lax619925.Series
end Lax619925.Series
end

-- Lax619925.Shuffle
section
namespace Lax619925.Shuffle
end Lax619925.Shuffle
end

-- Lax619925.CDA
section
namespace Lax619925.CDA

open Lax619925.Series Lax619925.Shuffle

/-- An exponential multivariate power series in `d` variables, identified with
    its coefficient sequence (the series is `Σ_n f_n x^n / n!`). -/
abbrev ExpPowerSeries (d : ℕ) := (Fin d → ℕ) → ℚ

/-- The partial derivative in the `j`-th coordinate:
    `(expDeriv d j f) n = f (n + e_j)`.  In the exponential normalisation this is
    the shift in the `j`-th coordinate; the partial derivatives commute. -/
def expDeriv (d : ℕ) (j : Fin d) (f : ExpPowerSeries d) : ExpPowerSeries d :=
  fun n => f (fun i => n i + if i = j then 1 else 0)

end Lax619925.CDA
end
