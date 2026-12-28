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

-- Lax696206.SquareSystem
section
namespace Lax696206.SquareSystem

open Lax696206.Presentations Lax696206.Systems Lax696206.Solutions Lax696206.SquarePresentation
  Lax696206.WordSystem

/-- The word `w = x`. -/
def w : Word Gen := [gen Gen.x]

/-- The variable `p^{xx}_k`, for `k ≤ 2`. -/
def pxx (k : ℕ) (hk : k ≤ 2) : Var square w :=
  p square w xx (Or.inl rfl) k hk

end Lax696206.SquareSystem
end
