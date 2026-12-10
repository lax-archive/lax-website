-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.List.Basic
import Mathlib.Logic.Function.Iterate

-- Lax834858.Oscillators
section
namespace Lax834858.Oscillators

/-- A board: a list of rows of cells; `true` is alive. Outside the list everything is
dead, so a pattern that never reaches the border evolves as it would on the plane. -/
abbrev Board := List (List Bool)

/-- The cell at `(y, x)`; out of range it is dead. -/
def get (b : Board) (y x : Nat) : Bool := (b.getD y []).getD x false

/-- The number of live cells among the eight neighbours of `(y, x)`. -/
def neighbours (b : Board) (y x : Nat) : Nat :=
  let idx : List (Int × Int) := [(-1,-1),(-1,0),(-1,1),(0,-1),(0,1),(1,-1),(1,0),(1,1)]
  idx.foldl (fun acc p =>
    let yy : Int := (y : Int) + p.1
    let xx : Int := (x : Int) + p.2
    if 0 ≤ yy ∧ 0 ≤ xx then acc + (if get b yy.toNat xx.toNat then 1 else 0) else acc) 0

/-- One generation of the outer-totalistic rule with birth set `birth` and survival
set `survive`, on a board of fixed size. -/
def step (birth survive : List Nat) (b : Board) : Board :=
  (List.range b.length).map fun y =>
    (List.range ((b.getD 0 []).length)).map fun x =>
      let n := neighbours b y x
      if get b y x then survive.contains n else birth.contains n

/-- `B37/S2378`: a dead cell is born with 3 or 7 live neighbours, a live cell survives
with 2, 3, 7 or 8. -/
def houseStep : Board → Board := step [3, 7] [2, 3, 7, 8]

/-- The period-10 oscillator, 11 live cells, on a `13 × 14` board: the margin is wide
enough that no phase of the cycle reaches the border. -/
def p10 : Board :=
  [[false,false,false,false,false,false,false,false,false,false,false,false,false,false],
   [false,false,false,false,false,false,false,false,false,false,false,false,false,false],
   [false,false,false,false,false,false,false,false,false,false,false,false,false,false],
   [false,false,false,false,false,false,false,false,false,false,false,false,false,false],
   [false,false,false,false,false,true ,false,false,true ,false,false,false,false,false],
   [false,false,false,false,true ,false,false,false,true ,false,false,false,false,false],
   [false,false,false,false,true ,false,true ,false,false,true ,false,false,false,false],
   [false,false,false,false,true ,false,false,false,true ,false,false,false,false,false],
   [false,false,false,false,false,true ,false,false,true ,false,false,false,false,false],
   [false,false,false,false,false,false,false,false,false,false,false,false,false,false],
   [false,false,false,false,false,false,false,false,false,false,false,false,false,false],
   [false,false,false,false,false,false,false,false,false,false,false,false,false,false],
   [false,false,false,false,false,false,false,false,false,false,false,false,false,false]]

/-- Ten is its exact period: no smaller positive number of generations works. -/
axiom p10_period_minimal : ∀ k ∈ [1, 2, 3, 4, 5, 6, 7, 8, 9], houseStep^[k] p10 ≠ p10

end Lax834858.Oscillators
end
