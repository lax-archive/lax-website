-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finite.Prod
import Mathlib.Data.Set.Defs
import Mathlib.Data.Set.Finite.Basic

-- Lax696206.Presentations
section
namespace Lax696206.Presentations

/-- A word over `X ∪ X⁻¹`. -/
abbrev Word (X : Type) : Type := List (X × Bool)

variable {X : Type}

/-- The letter `x` of `X ∪ X⁻¹`. -/
abbrev gen (x : X) : X × Bool := (x, true)

/-- The letter `x⁻¹` of `X ∪ X⁻¹`. -/
abbrev inv (x : X) : X × Bool := (x, false)

/-- A finite presentation with generators `X`. -/
structure Presentation (X : Type) where
  /-- The relators. -/
  relators : Set (Word X)
  /-- There are finitely many relators. -/
  finite : relators.Finite

end Lax696206.Presentations
end

-- Lax696206.Systems
section
namespace Lax696206.Systems

/-- A system of equations over the variables `Y`. -/
structure System (Y : Type) where
  /-- The unit variable `e`. -/
  unit : Y
  /-- The equations: the triple `(a, b, c)` is the equation `ab = c`. -/
  eqs : Set (Y × Y × Y)
  /-- The marked variable `t`. -/
  marked : Y

end Lax696206.Systems
end

-- Lax696206.SystemPresentation
section
namespace Lax696206.SystemPresentation

open Lax696206.Presentations Lax696206.Systems

variable {Y : Type}

/-- The presentation `Γ_𝓘`: its generators are the variables, and its relators are the
one-letter word `e` and the word `a b c⁻¹` for each equation `ab = c`. -/
def presentation [Finite Y] (I : System Y) : Presentation Y where
  relators := insert [gen I.unit] ((fun (a, b, c) => [gen a, gen b, inv c]) '' I.eqs)
  finite := ((Set.toFinite I.eqs).image _).insert _

end Lax696206.SystemPresentation
end
