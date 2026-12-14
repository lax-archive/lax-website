-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.ZMod.Defs

-- Lax131068.StarComplex
section
namespace Lax131068.StarComplex

/-- A factor of a cell: a vertex other than the centre, or an edge. -/
inductive Factor (p : ℕ) : Type
  /-- The vertex at distance `k` from the centre on the path `r`. -/
  | vertex (k : ℕ) (r : ZMod p)
  /-- The edge of the path `r` between the distances `k` and `k + 1`. -/
  | edge (k : ℕ) (r : ZMod p)

/-- A cell is a finite sequence of factors. -/
abbrev Cell (p : ℕ) : Type := List (Factor p)

variable {p : ℕ}

/-- The factor belongs to the star with paths of length `n`. -/
def Factor.IsIn (n : ℕ) : Factor p → Prop
  | vertex k _ => 1 ≤ k ∧ k ≤ n
  | edge k _ => k < n

/-- The path `r` of a factor becomes the path `r + a`. -/
def Factor.shift (a : ZMod p) : Factor p → Factor p
  | vertex k r => vertex k (r + a)
  | edge k r => edge k (r + a)

/-- The action of `a : ZMod p` on cells. -/
def shift (a : ZMod p) (c : Cell p) : Cell p := c.map (Factor.shift a)

end Lax131068.StarComplex
end
