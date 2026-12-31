-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.List.Basic
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Nat.Size
import Mathlib.Data.Nat.Sqrt
import Mathlib.Data.Rat.Cast.Order
import Mathlib.Data.Rat.Floor
import Mathlib.Data.Real.Basic
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse
import Mathlib.LinearAlgebra.Matrix.PosDef
import Mathlib.Tactic.DeriveFintype

-- Lax633021.RationalCutBuffer
section
namespace Lax633021.RationalCutBuffer
end Lax633021.RationalCutBuffer
end

-- Lax633021.RoundedOracleSearch
section
namespace Lax633021.RoundedOracleSearch
end Lax633021.RoundedOracleSearch
end

-- Lax633021.ExactSearch
section
namespace Lax633021.ExactSearch

open Matrix Lax633021.RoundedOracleSearch Lax633021.RationalCutBuffer

variable {n d m : ℕ} {R : Type}

abbrev Rows (d m : ℕ) := Fin m → Fin d → ℤ

def columns (C : Rows d m) : Matrix (Fin d) (Fin m) ℚ :=
  Matrix.of fun i j => C j i

noncomputable def project (C : Rows d m) (x : Fin d → ℚ) :=
  let A := columns C
  x - A *ᵥ ((Aᵀ * A)⁻¹ *ᵥ (Aᵀ *ᵥ x))

end Lax633021.ExactSearch
end
