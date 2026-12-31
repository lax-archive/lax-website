-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Nat.Factorial.Basic
import Mathlib.LinearAlgebra.Lagrange

-- Lax633021.TensorTest
section
namespace Lax633021.TensorTest

open Polynomial

open scoped Classical

variable {X K : Type} [Field K] {d : ℕ}

variable [Fintype X]

def loss (d : ℕ) := 2 ^ (3 * d * d)

end Lax633021.TensorTest
end
