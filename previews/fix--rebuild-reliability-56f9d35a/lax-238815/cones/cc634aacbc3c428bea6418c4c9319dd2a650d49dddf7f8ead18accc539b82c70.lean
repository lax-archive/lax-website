-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.List.Basic

-- Lax238815.BoundedTiling
section
namespace Lax238815.BoundedTiling

/-- A tiling system over the colours `C`: its horizontal constraints `H` and
its vertical constraints `V`. -/
structure TilingSystem (C : Type) where
  /-- `H c d`: the colour `d` may stand immediately to the right of `c`. -/
  H : C → C → Prop
  /-- `V c d`: the colour `d` may stand immediately above `c`. -/
  V : C → C → Prop

variable {C : Type}

end Lax238815.BoundedTiling
end
