-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.Card
import Mathlib.Data.ZMod.Basic

-- Lax490680.Placement
section
namespace Lax490680.Placement

abbrev Word (r : ℕ) := Fin r → ZMod 4

end Lax490680.Placement
end
