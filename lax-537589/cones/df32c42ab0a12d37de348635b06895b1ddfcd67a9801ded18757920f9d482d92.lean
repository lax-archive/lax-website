-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib

-- Lax537589.GreenSlice
section
namespace Lax537589.GreenSlice

noncomputable section

def c19SliceDiagonal (x y : ℝ) : ℝ :=
  (2/3)*(6-Real.cos x-Real.cos y-Real.cos x*Real.cos y)

def c19SliceAdjacent (x y : ℝ) : ℝ :=
  (2/3)*(1+Real.cos x+Real.cos y)

def latticeSliceDiscriminant (a b : ℝ) : ℝ := Real.sqrt (a^2-b^2)

axiom c19_slice_discriminant_lower (x y : ℝ) (hx : |x| ≤ Real.pi) (hy : |y| ≤ Real.pi) :
    max |x| |y| / Real.pi ≤
      latticeSliceDiscriminant (c19SliceDiagonal x y) (c19SliceAdjacent x y)

end

end Lax537589.GreenSlice
end
