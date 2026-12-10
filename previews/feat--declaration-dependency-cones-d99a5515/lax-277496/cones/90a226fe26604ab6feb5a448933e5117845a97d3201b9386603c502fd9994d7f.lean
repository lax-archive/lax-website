-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib

-- Lax277496.CubicalTwoFlavor
section
namespace Lax277496.CubicalTwoFlavor.cellBit0
end Lax277496.CubicalTwoFlavor.cellBit0

namespace Lax277496.CubicalTwoFlavor.cellBit1
end Lax277496.CubicalTwoFlavor.cellBit1

namespace Lax277496.CubicalTwoFlavor.cellBit2
end Lax277496.CubicalTwoFlavor.cellBit2

namespace Lax277496.CubicalTwoFlavor

noncomputable section

abbrev CubeCorner := Fin 8

def cellFlip0 : CubeCorner → CubeCorner
  | 0 => 4 | 1 => 5 | 2 => 6 | 3 => 7
  | 4 => 0 | 5 => 1 | 6 => 2 | _ => 3

def cellFlip1 : CubeCorner → CubeCorner
  | 0 => 2 | 1 => 3 | 2 => 0 | 3 => 1
  | 4 => 6 | 5 => 7 | 6 => 4 | _ => 5

def cellFlip2 : CubeCorner → CubeCorner
  | 0 => 1 | 1 => 0 | 2 => 3 | 3 => 2
  | 4 => 5 | 5 => 4 | 6 => 7 | _ => 6

def incidenceFlip (axis : Fin 3) : CubeCorner → CubeCorner :=
  match axis with | 0 => cellFlip0 | 1 => cellFlip1 | _ => cellFlip2

end

end Lax277496.CubicalTwoFlavor
end
