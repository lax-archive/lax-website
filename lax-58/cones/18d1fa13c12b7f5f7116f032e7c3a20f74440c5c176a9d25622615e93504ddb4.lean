-- Lax dependency cone
-- Lean: v4.30.0
-- Mathlib: c5ea00351c28e24afc9f0f84379aa41082b1188f

import Mathlib.Data.List.Basic
import Mathlib.Data.Set.Basic

-- Lax13.Ram
section
namespace Lax13.Ram
end Lax13.Ram
end

-- Lax13.RamComputes
section
namespace Lax13.RamComputes
end Lax13.RamComputes
end

-- Lax58.StructuralPresentation
section
namespace Lax58.StructuralPresentation
end Lax58.StructuralPresentation
end

-- Lax58.WordArena
section
namespace Lax58.WordArena
end Lax58.WordArena
end

-- Lax58.RamComplexity
section
namespace Lax58.RamComplexity

open Lax13.Ram Lax13.RamComputes

open Lax58.StructuralPresentation Lax58.WordArena

universe u v

/-- A Boolean result occupies one output word: false is zero, true is one. -/
def boolOutput (b : Bool) : List Nat := [if b then 1 else 0]

end Lax58.RamComplexity
end
