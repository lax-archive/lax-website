-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Analytic.Order
import Mathlib.Analysis.Calculus.LocalExtr.Rolle
import Mathlib.Analysis.Complex.Basic
import Mathlib.Analysis.Convex.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Data.List.Sort

-- Lax435692.ScalarEquation
section
namespace Lax435692.ScalarEquation
end Lax435692.ScalarEquation
end

-- Lax435692.DiskZeros
section
namespace Lax435692.DiskZeros

open ScalarEquation Metric

def factor (m : ℕ) := 4 * m.factorial * 8^(m-1)

end Lax435692.DiskZeros
end
