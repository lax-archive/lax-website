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

/-- The cells of `K` with at most `N` factors, for paths of length `n`: some
factor is the end of a path. -/
def InK (n N : ℕ) (c : Cell p) : Prop :=
  (∀ x ∈ c, x.IsIn n) ∧ (∃ r, Factor.vertex n r ∈ c) ∧ c.length ≤ N

end Lax131068.StarComplex
end
