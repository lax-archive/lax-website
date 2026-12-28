-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.NNReal.Basic

-- Lax455465.ProductNetwork
section
open scoped BigOperators NNReal

namespace Lax455465.ProductNetwork

/-- The nonnegative weights whose products specify the demands. -/
abbrev VertexWeight (n : ℕ) := Fin n → ℝ≥0

/-- The number of vertices with positive weight. -/
noncomputable def supportCount {n : ℕ} (π : VertexWeight n) : ℕ :=
  (Finset.univ.filter fun v => 0 < π v).card

end Lax455465.ProductNetwork
end
