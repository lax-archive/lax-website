-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.List.Defs
import Mathlib.Algebra.Group.Basic
import Mathlib.Algebra.Group.Defs
import Mathlib.Data.Set.Finite.Basic

-- Lax696206.Presentations
section
namespace Lax696206.Presentations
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
