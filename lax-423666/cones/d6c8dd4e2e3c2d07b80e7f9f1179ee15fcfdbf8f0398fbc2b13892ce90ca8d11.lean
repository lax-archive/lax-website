-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib

-- Lax423666.CubicalC19
section
namespace Lax423666.CubicalC19

noncomputable section

abbrev CubeCorner := Fin 8

def cellBit0 : CubeCorner → Nat
  | 0 | 1 | 2 | 3 => 0
  | _ => 1

end

end Lax423666.CubicalC19
end
