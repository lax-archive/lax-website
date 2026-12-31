-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Nat.Factorial.Basic
import Mathlib.LinearAlgebra.Lagrange

-- Lax633021.TensorTest
section
namespace Lax633021.TensorTest
end Lax633021.TensorTest
end

-- Lax633021.GridGap
section
namespace Lax633021.GridGap
end Lax633021.GridGap
end

-- Lax633021.LineChecks
section
namespace Lax633021.LineChecks

open TensorTest GridGap

open scoped Classical

variable {X K : Type} [Field K] {d : ℕ}

noncomputable def mistakes {Y : Type} [Fintype Y] (P : Y → Prop) :=
  ∑ z, if P z then (0 : ℕ) else 1

end Lax633021.LineChecks
end
