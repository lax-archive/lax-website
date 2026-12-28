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

-- Lax696206.Survival
section
namespace Lax696206.Survival

open Lax696206.Presentations Lax696206.PresentationHoms

variable {X : Type}

/-- The word `w` survives in a finite quotient of `Γ`. -/
def SurvivesInFiniteQuotient (Γ : Presentation X) (w : Word X) : Prop :=
  ∃ (G : Type) (_ : Group G) (_ : Finite G) (φ : X → G), IsHom Γ φ ∧ value φ w ≠ 1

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

/-- The quasi-identity `q` holds in the group `G`: for all values of the variables, if every
equation of the premise holds, then so does the conclusion. -/
def HoldsIn (q : QuasiIdentity X) (G : Type) [Group G] : Prop :=
  ∀ φ : X → G, (∀ p ∈ q.premises, value φ p.1 = value φ p.2) →
    value φ q.conclusion.1 = value φ q.conclusion.2

/-- The quasi-identity stating that `w = 1` whenever all relators of `Γ` equal `1`. -/
def ofPresentation (Γ : Presentation X) (w : Word X) : QuasiIdentity X where
  premises := (fun r => (r, [])) '' Γ.relators
  finite := Γ.finite.image _
  conclusion := (w, [])

/-- A word survives in a finite quotient of `Γ` if and only if some finite group violates the
quasi-identity stating that `w = 1` whenever all relators equal `1`. -/
axiom survives_iff_exists_not_holdsIn [Finite X] (Γ : Presentation X) (w : Word X) :
    SurvivesInFiniteQuotient Γ w ↔
      ∃ (G : Type) (_ : Group G) (_ : Finite G), ¬ HoldsIn (ofPresentation Γ w) G

end Lax696206.QuasiIdentities
end
