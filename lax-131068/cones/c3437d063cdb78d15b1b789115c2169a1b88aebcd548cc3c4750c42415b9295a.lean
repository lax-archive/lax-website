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

/-- The vertex at distance `k` on the path `r`, as a sequence of at most one
factor: the centre, for `k = 0`, is omitted. -/
def point (k : ℕ) (r : ZMod p) : Cell p :=
  if k = 0 then [] else [.vertex k r]

/-- `f` is a facet of `c`: an edge of `c` is replaced by one of its ends. -/
def IsFacet (f c : Cell p) : Prop :=
  ∃ (u v : Cell p) (k : ℕ) (r : ZMod p), c = u ++ [.edge k r] ++ v ∧
    (f = u ++ point k r ++ v ∨ f = u ++ point (k + 1) r ++ v)

/-- The cells of `K` with at most `N` factors, for paths of length `n`: some
factor is the end of a path. -/
def InK (n N : ℕ) (c : Cell p) : Prop :=
  (∀ x ∈ c, x.IsIn n) ∧ (∃ r, Factor.vertex n r ∈ c) ∧ c.length ≤ N

end Lax131068.StarComplex
end

-- Lax131068.ZpTucker
section
namespace Lax131068.ZpTucker

open Lax131068.StarComplex

/-- A Tucker lemma for `ℤ_p`. -/
axiom zp_tucker (p n M : ℕ) (hp : 2 ≤ p) (hn : 0 < n)
    (m : Cell p → ZMod p) (ρ : Cell p → ℕ)
    (hm : ∀ c, InK n (M + 1) c → ∀ a, m (shift a c) = m c + a)
    (hρ : ∀ c, InK n (M + 1) c → ρ c < M) :
    ∃ c f, InK n (M + 1) c ∧ IsFacet f c ∧ m f ≠ m c ∧ ρ c ≤ ρ f

end Lax131068.ZpTucker
end
