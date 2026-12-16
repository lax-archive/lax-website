-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.List.Defs
import Mathlib.Algebra.Group.Defs
import Mathlib.Data.Set.Finite.Basic

-- Lax696206.Presentations
section
namespace Lax696206.Presentations

/-- A word over `X ∪ X⁻¹`. -/
abbrev Word (X : Type) : Type := List (X × Bool)

variable {X : Type}

end Lax696206.Presentations
end

-- Lax696206.PresentationHoms
section
namespace Lax696206.PresentationHoms

open Lax696206.Presentations

variable {X G : Type} [Group G]

/-- The value of a letter: `φ(x)` for the letter `x`, and `φ(x)⁻¹` for the letter `x⁻¹`. -/
def letterValue (φ : X → G) : X × Bool → G
  | (x, true) => φ x
  | (x, false) => (φ x)⁻¹

/-- The value `φ(w)` of a word `w`: the product of the values of its letters. -/
def value (φ : X → G) (w : Word X) : G :=
  (w.map (letterValue φ)).prod

end Lax696206.PresentationHoms
end
