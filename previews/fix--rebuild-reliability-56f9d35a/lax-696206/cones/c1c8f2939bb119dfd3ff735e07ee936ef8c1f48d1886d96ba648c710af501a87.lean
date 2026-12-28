-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finite.Defs
import Mathlib.Data.Set.Defs
import Mathlib.Data.Set.Finite.Basic

-- Lax696206.Presentations
section
namespace Lax696206.Presentations

/-- A word over `X ∪ X⁻¹`. -/
abbrev Word (X : Type) : Type := List (X × Bool)

variable {X : Type}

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
end Lax696206.Systems
end

-- Lax696206.WordSystem
section
namespace Lax696206.WordSystem

open Lax696206.Presentations Lax696206.Systems

variable {X : Type}

/-- The variables of the system `𝓘_{Γ,w}`. -/
inductive Var (Γ : Presentation X) (w : Word X) : Type where
  /-- A letter of `X ∪ X⁻¹`. -/
  | letter (y : X × Bool) : Var Γ w
  /-- The fresh unit variable `e`. -/
  | unit : Var Γ w
  /-- The prefix variable `p^π_{k+1}` of a word `π`, a relator or `w`, for `k < |π|`. -/
  | pref (π : Word X) (hπ : π ∈ Γ.relators ∨ π = w) (k : Fin π.length) : Var Γ w

variable (Γ : Presentation X) (w : Word X)

/-- The variable `p^π_k` of a word `π`, a relator or `w`, for `k ≤ |π|`; it is the unit
variable for `k = 0`. -/
def p (π : Word X) (hπ : π ∈ Γ.relators ∨ π = w) : (k : ℕ) → k ≤ π.length → Var Γ w
  | 0, _ => Var.unit
  | k + 1, hk => Var.pref π hπ ⟨k, hk⟩

end Lax696206.WordSystem
end
