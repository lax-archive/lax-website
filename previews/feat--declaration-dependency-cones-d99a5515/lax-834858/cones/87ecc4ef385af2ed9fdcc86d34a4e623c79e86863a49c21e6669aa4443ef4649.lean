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

end Lax834858.Oscillators
end
