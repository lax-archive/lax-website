-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib

-- Lax423666.CubicalC19
section
namespace Lax423666.CubicalC19.cellBit0
end Lax423666.CubicalC19.cellBit0

namespace Lax423666.CubicalC19.cellBit1
end Lax423666.CubicalC19.cellBit1

namespace Lax423666.CubicalC19.cellBit2
end Lax423666.CubicalC19.cellBit2

namespace Lax423666.CubicalC19.incidenceFlip
end Lax423666.CubicalC19.incidenceFlip

namespace Lax423666.CubicalC19

noncomputable section

abbrev CubeCorner := Fin 8

def cellFlip0 : CubeCorner → CubeCorner
  | 0 => 4 | 1 => 5 | 2 => 6 | 3 => 7
  | 4 => 0 | 5 => 1 | 6 => 2 | _ => 3

def cellFlip1 : CubeCorner → CubeCorner
  | 0 => 2 | 1 => 3 | 2 => 0 | 3 => 1
  | 4 => 6 | 5 => 7 | 6 => 4 | _ => 5

end

end Lax423666.CubicalC19
end
