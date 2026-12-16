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

/-- A word over `X ∪ X⁻¹`. -/
abbrev Word (X : Type) : Type := List (X × Bool)

variable {X : Type}

/-- The letter `x` of `X ∪ X⁻¹`. -/
abbrev gen (x : X) : X × Bool := (x, true)

/-- A finite presentation with generators `X`. -/
structure Presentation (X : Type) where
  /-- The relators. -/
  relators : Set (Word X)
  /-- There are finitely many relators. -/
  finite : relators.Finite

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

/-- The relator `xx`. -/
def xx : Word Gen := [gen Gen.x, gen Gen.x]

/-- The presentation `⟨x | xx⟩`. -/
def square : Presentation Gen where
  relators := {xx}
  finite := Set.finite_singleton _

end Lax696206.SquarePresentation
end
