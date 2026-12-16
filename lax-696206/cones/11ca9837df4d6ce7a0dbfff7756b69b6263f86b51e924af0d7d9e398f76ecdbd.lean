-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.List.Defs
import Mathlib.Algebra.Group.Basic
import Mathlib.Algebra.Group.Defs
import Mathlib.Algebra.GroupWithZero.Units.Fintype
import Mathlib.Data.Finite.Defs
import Mathlib.Data.Set.Defs
import Mathlib.Data.Set.Finite.Basic
import Mathlib.GroupTheory.OrderOfElement

-- Lax696206.Systems
section
namespace Lax696206.Systems
end Lax696206.Systems
end

-- Lax696206.Solutions
section
namespace Lax696206.Solutions
end Lax696206.Solutions
end

-- Lax696206.Presentations
section
namespace Lax696206.Presentations

/-- A word over `X ∪ X⁻¹`. -/
abbrev Word (X : Type) : Type := List (X × Bool)

variable {X : Type}

/-- The letter `x` of `X ∪ X⁻¹`. -/
abbrev gen (x : X) : X × Bool := (x, true)

end Lax696206.Presentations
end

-- Lax696206.PresentationHoms
section
namespace Lax696206.PresentationHoms
end Lax696206.PresentationHoms
end

-- Lax696206.SquarePresentation
section
namespace Lax696206.SquarePresentation

open Lax696206.Presentations Lax696206.PresentationHoms

/-- The set of generators, with the single generator `x`. -/
inductive Gen : Type where
  /-- The generator `x`. -/
  | x : Gen

end Lax696206.SquarePresentation
end

-- Lax696206.WordSystem
section
namespace Lax696206.WordSystem
end Lax696206.WordSystem
end

-- Lax696206.SquareSystem
section
namespace Lax696206.SquareSystem

open Lax696206.Presentations Lax696206.Systems Lax696206.Solutions Lax696206.SquarePresentation
  Lax696206.WordSystem

/-- The word `w = x`. -/
def w : Word Gen := [gen Gen.x]

end Lax696206.SquareSystem
end
