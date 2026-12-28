-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Data.Finset.Lattice.Fold
import Mathlib.Data.Fintype.BigOperators

-- Lax434175.Problems
section
namespace Lax434175.Problems
end Lax434175.Problems
end

-- Lax434175.MachineCovering
section
namespace Lax434175.MachineCovering

open Lax434175.Problems

structure Inst where
  jobs : ℕ
  machines : ℕ
  p : Fin jobs → ℕ

end Lax434175.MachineCovering
end
