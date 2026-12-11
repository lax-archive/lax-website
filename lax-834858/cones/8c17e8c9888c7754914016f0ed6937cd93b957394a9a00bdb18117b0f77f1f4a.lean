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

end Lax834858.Oscillators
end
