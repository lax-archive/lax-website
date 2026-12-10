-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib

-- Lax423666.CubicalC19
section
namespace Lax423666.CubicalC19.cellFlip0
end Lax423666.CubicalC19.cellFlip0

namespace Lax423666.CubicalC19.incidenceFlip
end Lax423666.CubicalC19.incidenceFlip

namespace Lax423666.CubicalC19

noncomputable section

abbrev CubeCorner := Fin 8

abbrev Cell8 := CubeCorner → ℂ

def cellBit0 : CubeCorner → Nat
  | 0 | 1 | 2 | 3 => 0
  | _ => 1

def cellBit1 : CubeCorner → Nat
  | 0 | 1 | 4 | 5 => 0
  | _ => 1

def cellBit2 : CubeCorner → Nat
  | 0 | 2 | 4 | 6 => 0
  | _ => 1

def parityBeta (amplitude : Cell8) : Cell8 :=
  fun corner =>
    if (cellBit0 corner + cellBit1 corner + cellBit2 corner) % 2 = 0 then
      amplitude corner
    else
      -amplitude corner

end

end Lax423666.CubicalC19
end
