-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Analytic.Order
import Mathlib.Analysis.Calculus.LocalExtr.Rolle
import Mathlib.Analysis.Convex.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Data.List.Sort

-- Lax435692.Hermite
section
namespace Lax435692.Hermite
end Lax435692.Hermite
end

-- Lax435692.ScalarEquation
section
namespace Lax435692.ScalarEquation

open Set Hermite

variable {K : Type*} [NontriviallyNormedField K]

def Small (m : ℕ) (c : ℕ → ℝ) (r : ℝ) : Prop :=
  ∑ i ∈ Finset.range m, c (i+1) * r^(i+1) / (i+1).factorial < 1

end Lax435692.ScalarEquation
end

-- Lax435692.Subdivision
section
namespace Lax435692.Subdivision

open ScalarEquation Set

axiom small_of_product {m : ℕ} {H r : ℝ} (hH : 0 ≤ H) (hr : 0 ≤ r)
    (hs : H*r < Real.log 2) : Small m (fun k => H^k) r

end Lax435692.Subdivision
end
