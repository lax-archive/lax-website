-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.List.Defs
import Mathlib.Algebra.Group.Defs
import Mathlib.Computability.Primrec.List
import Mathlib.Computability.Reduce
import Mathlib.Data.Finite.Defs
import Mathlib.Data.Set.Defs
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Order.Fin.Basic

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

-- Lax696206.SolvabilityProblem
section
namespace Lax696206.SolvabilityProblem

open Lax696206.Systems

/-- A coded system over the variables `0, …, n`. -/
structure SystemCode where
  /-- The largest variable `n`. -/
  maxVar : ℕ
  /-- The unit variable. -/
  unit : ℕ
  /-- The equations: the triple `(a, b, c)` is the equation `ab = c`. -/
  eqs : List (ℕ × ℕ × ℕ)
  /-- The marked variable. -/
  marked : ℕ

/-- A coded system is the tuple of its four components. -/
def systemCodeEquiv : SystemCode ≃ ℕ × ℕ × List (ℕ × ℕ × ℕ) × ℕ where
  toFun c := (c.maxVar, c.unit, c.eqs, c.marked)
  invFun x := ⟨x.1, x.2.1, x.2.2.1, x.2.2.2⟩
  left_inv := fun _ => rfl
  right_inv := fun _ => rfl

instance : Primcodable SystemCode := Primcodable.ofEquiv _ systemCodeEquiv

/-- The system over the variables `0, …, n` described by a code. -/
def SystemCode.toSystem (c : SystemCode) : System (Fin (c.maxVar + 1)) where
  unit := Fin.clamp c.unit c.maxVar
  eqs := {e | ∃ a b d, (a, b, d) ∈ c.eqs ∧
    e = (Fin.clamp a c.maxVar, Fin.clamp b c.maxVar, Fin.clamp d c.maxVar)}
  marked := Fin.clamp c.marked c.maxVar

end Lax696206.SolvabilityProblem
end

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

-- Lax696206.ManyOneEquivalence
section
namespace Lax696206.ManyOneEquivalence

open Lax696206.Presentations Lax696206.Solutions Lax696206.SolvabilityProblem Lax696206.Survival

/-- A coded presentation over the generators `0, …, n - 1`. -/
structure PresentationCode where
  /-- The number `n` of generators. -/
  gens : ℕ
  /-- The relators. -/
  relators : List (List (ℕ × Bool))

/-- A coded presentation is the pair of its two components. -/
def presentationCodeEquiv : PresentationCode ≃ ℕ × List (List (ℕ × Bool)) where
  toFun c := (c.gens, c.relators)
  invFun x := ⟨x.1, x.2⟩
  left_inv := fun _ => rfl
  right_inv := fun _ => rfl

instance : Primcodable PresentationCode := Primcodable.ofEquiv _ presentationCodeEquiv

/-- The word over the generators `0, …, n - 1` described by a list of letters; letters whose
number is at least `n` are skipped. -/
def toWord (n : ℕ) (v : List (ℕ × Bool)) : Word (Fin n) :=
  v.filterMap fun y => if h : y.1 < n then some (⟨y.1, h⟩, y.2) else none

/-- The presentation described by a code. -/
def PresentationCode.toPresentation (c : PresentationCode) : Presentation (Fin c.gens) where
  relators := {r | r ∈ c.relators.map (toWord c.gens)}
  finite := List.finite_toSet _

/-- Survival of a given word in a finite quotient of a given presentation and solvability of a
given system in some finite group are many-one equivalent. -/
axiom manyOneEquiv_survives_hasSolution :
    ManyOneEquiv
      (fun x : PresentationCode × List (ℕ × Bool) =>
        SurvivesInFiniteQuotient x.1.toPresentation (toWord x.1.gens x.2))
      (fun c : SystemCode => HasSolutionInFiniteGroup c.toSystem)

end Lax696206.ManyOneEquivalence
end
