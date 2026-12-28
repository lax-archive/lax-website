-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.List.Defs
import Mathlib.Algebra.Group.Defs
import Mathlib.Data.Finite.Defs
import Mathlib.Data.Finite.Prod
import Mathlib.Data.Set.Defs
import Mathlib.Data.Set.Finite.Basic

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

-- Lax696206.Solutions
section
namespace Lax696206.Solutions

open Lax696206.Systems

variable {Y : Type}

/-- The assignment `g` is a solution of the system `I` in the finite group `G`. -/
def IsSolution {G : Type} [Group G] [Finite G] (I : System Y) (g : Y → G) : Prop :=
  g I.unit = 1 ∧ (∀ a b c, (a, b, c) ∈ I.eqs → g a * g b = g c) ∧ g I.marked ≠ 1

/-- The system `I` has a solution in some finite group. -/
def HasSolutionInFiniteGroup (I : System Y) : Prop :=
  ∃ (G : Type) (_ : Group G) (_ : Finite G) (g : Y → G), IsSolution I g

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

/-- The one-letter word `t`. -/
def markedWord (I : System Y) : Word Y :=
  [gen I.marked]

end Lax696206.SystemPresentation
end

-- Lax696206.FromEquationsToWords
section
namespace Lax696206.FromEquationsToWords

open Lax696206.Systems Lax696206.Solutions Lax696206.Survival Lax696206.SystemPresentation

/-- The word `t` survives in a finite quotient of `Γ_𝓘` if and only if `𝓘` has a solution in
some finite group. -/
axiom survives_iff_hasSolution {Y : Type} [Finite Y] (I : System Y) :
    SurvivesInFiniteQuotient (presentation I) (markedWord I) ↔ HasSolutionInFiniteGroup I

end Lax696206.FromEquationsToWords
end
