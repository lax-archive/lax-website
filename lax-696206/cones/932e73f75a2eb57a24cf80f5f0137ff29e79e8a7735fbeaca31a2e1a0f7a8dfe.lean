-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.List.Defs
import Mathlib.Algebra.Group.Defs
import Mathlib.Data.Finite.Defs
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
end Lax696206.PresentationHoms
end

-- Lax696206.Survival
section
namespace Lax696206.Survival
end Lax696206.Survival
end

-- Lax696206.QuasiIdentities
section
namespace Lax696206.QuasiIdentities

open Lax696206.Presentations Lax696206.PresentationHoms Lax696206.Survival

variable {X : Type}

/-- A quasi-identity over the variables `X`. -/
structure QuasiIdentity (X : Type) where
  /-- The equations `v = v'` of the premise, as pairs `(v, v')`. -/
  premises : Set (Word X × Word X)
  /-- There are finitely many premises. -/
  finite : premises.Finite
  /-- The equation `v = v'` of the conclusion, as the pair `(v, v')`. -/
  conclusion : Word X × Word X

end Lax696206.QuasiIdentities
end
