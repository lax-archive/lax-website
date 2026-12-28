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

universe u

/-- The universal shape of structurally finite data. -/
inductive Raw where
  | nat : Nat → Raw
  | pair : Raw → Raw → Raw
  deriving DecidableEq

namespace Raw

/-- Number of nodes in a universal structural representation. -/
def nodes : Raw → Nat
  | .nat _ => 1
  | .pair a b => nodes a + nodes b + 1

/-- Largest natural-number payload occurring in a representation. -/
def maxNat : Raw → Nat
  | .nat n => n
  | .pair a b => max a.maxNat b.maxNat

end Raw

/-- An encoder into the universal shape and a partial inverse. -/
structure Presentation (α : Type u) where
  toRaw : α → Raw
  fromRaw : Raw → Option α

namespace Presentation

end Presentation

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

/-- Input size and payload magnitude for a specified presentation. -/
def inputMagnitudeUsing {α : Type u} (input : Presentation α) (x : α) : Nat :=
  (input.toRaw x).nodes + (input.toRaw x).maxNat + 1

end Lax58.RamComplexity
end
