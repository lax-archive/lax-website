-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib

-- Lax277496.CubicalTwoFlavor
section
namespace Lax277496.CubicalTwoFlavor.cellBit1
end Lax277496.CubicalTwoFlavor.cellBit1

namespace Lax277496.CubicalTwoFlavor.cellBit2
end Lax277496.CubicalTwoFlavor.cellBit2

namespace Lax277496.CubicalTwoFlavor.cellFlip0
end Lax277496.CubicalTwoFlavor.cellFlip0

namespace Lax277496.CubicalTwoFlavor.incidenceFlip
end Lax277496.CubicalTwoFlavor.incidenceFlip

namespace Lax277496.CubicalTwoFlavor

noncomputable section

abbrev CubeCorner := Fin 8

def cellBit0 : CubeCorner → Nat
  | 0 | 1 | 2 | 3 => 0 | _ => 1

end

end Lax277496.CubicalTwoFlavor
end
