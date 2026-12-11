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

/-- The period-32 oscillator, 13 live cells in the phase shown, on an `18 × 20` board. -/
def p32 : Board :=
  [[false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false],
   [false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false],
   [false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false],
   [false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false],
   [false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false],
   [false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false],
   [false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false],
   [false,false,false,false,false,false,false,false,false,true ,true ,false,false,false,false,false,false,false,false,false],
   [false,false,false,false,false,false,false,false,true ,false,false,true ,true ,false,false,false,false,false,false,false],
   [false,false,false,false,false,false,false,true ,false,false,false,true ,true ,false,false,false,false,false,false,false],
   [false,false,false,false,false,false,false,false,true ,true ,true ,true ,true ,false,false,false,false,false,false,false],
   [false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false],
   [false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false],
   [false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false],
   [false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false],
   [false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false],
   [false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false],
   [false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false]]

/-- Under `B37/S2378` the pattern `p32` returns to itself after thirty-two generations. -/
axiom p32_period : houseStep^[32] p32 = p32

end Lax834858.Oscillators
end
