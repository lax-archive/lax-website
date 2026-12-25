-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.List.Basic

-- Lax238815.BoundedTiling
section
namespace Lax238815.BoundedTiling

/-- A tiling system over the colours `C`: its horizontal constraints `H` and
its vertical constraints `V`. -/
structure TilingSystem (C : Type) where
  /-- `H c d`: the colour `d` may stand immediately to the right of `c`. -/
  H : C → C → Prop
  /-- `V c d`: the colour `d` may stand immediately above `c`. -/
  V : C → C → Prop

variable {C : Type}

/-- `t` is a `T`-tiling of the square grid of side `m`: horizontally and
vertically adjacent cells of the grid respect the constraints of `T`. -/
def TilingSystem.Tiles (T : TilingSystem C) (m : ℕ) (t : ℕ → ℕ → C) : Prop :=
  (∀ i j, i + 1 < m → j < m → T.H (t i j) (t (i + 1) j)) ∧
    ∀ i j, i < m → j + 1 < m → T.V (t i j) (t i (j + 1))

/-- The word `c` is the initial condition of length `|c|` of `t`: the bottom
row of `t` starts with `c`. -/
def Initial (t : ℕ → ℕ → C) (c : List C) : Prop :=
  ∀ (i : ℕ) (h : i < c.length), t i 0 = c[i]

/-- The bounded tiling problem `BTP⟨C, H, V, f⟩`: the yes-instances are the
words `c` of length less than `f(|c|)` that are the initial condition of a
`T`-tiling of the square grid of side `f(|c|)`. -/
def BTP (T : TilingSystem C) (f : ℕ → ℕ) : Set (List C) :=
  {c | c.length < f c.length ∧
    ∃ t : ℕ → ℕ → C, T.Tiles (f c.length) t ∧ Initial t c}

end Lax238815.BoundedTiling
end
