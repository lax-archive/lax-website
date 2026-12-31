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

def bound (d H : ℕ) := d.factorial * (d*H^2+1)^d

def factor (d H : ℕ) := d*H*(d*bound d H)+1

def growth (d H : ℕ) := (d*H+1)*factor d H+1

def denom (d H : ℕ) := 2 * growth d H ^ (d+1)

def bits (n H : ℕ) := Nat.size (8*n*(n*H)*denom (n+1) H) + 2

end Lax633021.ExactSearch
end
