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

end Lax696206.Solutions
end

-- Lax696206.RunningExample
section
namespace Lax696206.RunningExample

open Lax696206.Systems Lax696206.Solutions

/-- The variables `e` and `x`. -/
inductive Var : Type where
  /-- The unit variable `e`. -/
  | e : Var
  /-- The variable `x`. -/
  | x : Var

/-- The system with `Y = {e, x}`, `𝓡 = {xx = e}` and `t = x`. -/
def system : System Var where
  unit := Var.e
  eqs := {(Var.x, Var.x, Var.e)}
  marked := Var.x

end Lax696206.RunningExample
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

/-- The equations of the system `𝓘_{Γ,w}`: `Equation Γ w a b c` is the equation
`ab = c`. -/
inductive Equation : Var Γ w → Var Γ w → Var Γ w → Prop
  /-- The inverse equation `x x⁻¹ = e` of a generator `x`. -/
  | inverse (x : X) : Equation (Var.letter (gen x)) (Var.letter (inv x)) Var.unit
  /-- The prefix equation `p^π_k y_{k+1} = p^π_{k+1}` of a word `π = y₁ ⋯ yₘ`, a relator
  or `w`, for `k < m`. -/
  | pref (π : Word X) (hπ : π ∈ Γ.relators ∨ π = w) (k : ℕ) (hk : k < π.length) :
      Equation (p Γ w π hπ k hk.le) (Var.letter π[k]) (p Γ w π hπ (k + 1) hk)
  /-- The closing equation `p^π_m e = e` of a relator `π` of length `m`. -/
  | closing (π : Word X) (hπ : π ∈ Γ.relators) :
      Equation (p Γ w π (Or.inl hπ) π.length le_rfl) Var.unit Var.unit

/-- The system `𝓘_{Γ,w}`; its marked variable is `p^w_m` for the length `m` of `w`. -/
def system : System (Var Γ w) where
  unit := Var.unit
  eqs := {e | Equation Γ w e.1 e.2.1 e.2.2}
  marked := p Γ w w (Or.inr rfl) w.length le_rfl

end Lax696206.WordSystem
end

-- Lax696206.SquareSystem
section
namespace Lax696206.SquareSystem

open Lax696206.Presentations Lax696206.Systems Lax696206.Solutions Lax696206.SquarePresentation
  Lax696206.WordSystem

/-- The word `w = x`. -/
def w : Word Gen := [gen Gen.x]

/-- The variable `x` of the system. -/
def x : Var square w := Var.letter (gen Gen.x)

/-- The unit variable `e` of the system. -/
def e : Var square w := Var.unit

/-- An assignment of `e` and `x` is a solution of the running example if and only if it
extends to a solution of the system. -/
axiom isSolution_runningExample_iff {G : Type} [Group G] [Finite G]
    (h : RunningExample.Var → G) :
    IsSolution RunningExample.system h ↔
      ∃ g : Var square w → G, IsSolution (system square w) g ∧
        g e = h RunningExample.Var.e ∧ g x = h RunningExample.Var.x

end Lax696206.SquareSystem
end
