-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.Ring.Int
import Mathlib.Algebra.Polynomial.Coeff
import Mathlib.Analysis.Convex.Hull
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Data.Int.Interval
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Ring

-- Lax219221.Signatures
section
namespace Lax219221.Signatures
end Lax219221.Signatures
end

-- Lax219221.Position
section
namespace Lax219221.Position
end Lax219221.Position
end

-- Lax219221.OneLineHoles
section
namespace Lax219221.OneLineHoles

open Lax219221.Signatures Lax219221.Position Finset Polynomial

/-- The point of the graph of `f` over `i`. -/
def pt (f : ℤ → ℝ) (i : ℤ) : ℝ × ℝ := ((i : ℝ), f i)

/-- `H` is a hole of the set of the points `(i, f i)`, `0 ≤ i ≤ t`: no point of the set lies in the
convex hull of the other points of `H`. -/
def IsHole (f : ℤ → ℝ) (t : ℤ) (H : Finset ℤ) : Prop :=
  H ⊆ Icc 0 t ∧ ∀ k ∈ Icc 0 t, pt f k ∉ convexHull ℝ (pt f '' ((H.erase k : Finset ℤ) : Set ℤ))

open Classical in
/-- The holes which contain the first and the last point. -/
noncomputable def holes (f : ℤ → ℝ) (t : ℤ) : Finset (Finset ℤ) :=
  (Icc 0 t).powerset.filter fun H => 0 ∈ H ∧ t ∈ H ∧ IsHole f t H

end Lax219221.OneLineHoles
end
