-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Finset.Prod
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Real.Basic

-- Lax331100.Geometry
section
namespace Lax331100.Geometry
end Lax331100.Geometry
end

-- Lax331100.Hull
section
namespace Lax331100.Hull

open Geometry

structure Form where
  a : ℝ
  b : ℝ
  c : ℝ
  regular : a ≠ 0 ∨ b ≠ 0

end Lax331100.Hull
end
