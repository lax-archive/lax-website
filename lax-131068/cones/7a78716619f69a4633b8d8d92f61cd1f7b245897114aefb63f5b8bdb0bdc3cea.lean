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

/-- The vertex at distance `k` on the path `r`, as a sequence of at most one
factor: the centre, for `k = 0`, is omitted. -/
def point (k : ℕ) (r : ZMod p) : Cell p :=
  if k = 0 then [] else [.vertex k r]

/-- `f` is a facet of `c`: an edge of `c` is replaced by one of its ends. -/
def IsFacet (f c : Cell p) : Prop :=
  ∃ (u v : Cell p) (k : ℕ) (r : ZMod p), c = u ++ [.edge k r] ++ v ∧
    (f = u ++ point k r ++ v ∨ f = u ++ point (k + 1) r ++ v)

end Lax131068.StarComplex
end
