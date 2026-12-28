-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.List.Defs
import Mathlib.Algebra.Group.Defs
import Mathlib.Data.Set.Finite.Basic
import Mathlib.GroupTheory.PresentedGroup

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

/-- The assignment `φ` is a homomorphism from `Γ` to `G`: every relator evaluates to `1`. -/
def IsHom (Γ : Presentation X) (φ : X → G) : Prop :=
  ∀ r ∈ Γ.relators, value φ r = 1

end Lax696206.PresentationHoms
end

-- Lax696206.PresentedGroups
section
namespace Lax696206.PresentedGroups

open Lax696206.Presentations Lax696206.PresentationHoms

variable {X G : Type} [Group G]

/-- The group that `Γ` presents. -/
abbrev presentedGroup (Γ : Presentation X) : Type :=
  PresentedGroup (FreeGroup.mk '' Γ.relators)

/-- Every homomorphism from `Γ` is the restriction of a unique group homomorphism from the
group that `Γ` presents. -/
axiom existsUnique_extension [Finite X] (Γ : Presentation X) (φ : X → G) (h : IsHom Γ φ) :
    ∃! f : presentedGroup Γ →* G, ∀ x, f (PresentedGroup.of x) = φ x

end Lax696206.PresentedGroups
end
