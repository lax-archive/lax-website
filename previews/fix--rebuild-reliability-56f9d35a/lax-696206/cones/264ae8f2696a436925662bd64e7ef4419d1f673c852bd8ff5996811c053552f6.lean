-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Group.Defs
import Mathlib.Computability.Halting
import Mathlib.Computability.Primrec.List
import Mathlib.Data.Finite.Defs
import Mathlib.Data.Set.Defs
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

-- Lax696206.EquationsUndecidable
section
namespace Lax696206.EquationsUndecidable

open Lax696206.Solutions Lax696206.SolvabilityProblem

/-- No algorithm decides whether a given system has a solution in some finite group. -/
axiom not_computablePred_hasSolutionInFiniteGroup :
    ¬ ComputablePred fun c : SystemCode => HasSolutionInFiniteGroup c.toSystem

end Lax696206.EquationsUndecidable
end
