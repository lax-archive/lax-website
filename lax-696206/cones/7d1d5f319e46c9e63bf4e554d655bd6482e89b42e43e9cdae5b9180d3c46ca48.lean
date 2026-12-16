-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Group.Defs
import Mathlib.Algebra.GroupWithZero.Units.Fintype
import Mathlib.Computability.DFA
import Mathlib.Computability.Language
import Mathlib.Data.Finite.Defs
import Mathlib.Data.List.Chain
import Mathlib.Data.List.Infix
import Mathlib.Data.Set.Basic
import Mathlib.Data.Set.Defs
import Mathlib.Data.Set.Function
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

-- Lax696206.WiringEquations
section
namespace Lax696206.WiringEquations
end Lax696206.WiringEquations
end

-- Lax696206.Gadgets
section
namespace Lax696206.Gadgets
end Lax696206.Gadgets
end

-- Lax696206.SixLists
section
namespace Lax696206.SixLists
end Lax696206.SixLists
end

-- Lax696206.Blocks
section
namespace Lax696206.Blocks
end Lax696206.Blocks
end

-- Lax696206.RootLists
section
namespace Lax696206.RootLists
end Lax696206.RootLists
end

-- Lax696206.NeutralityEquations
section
namespace Lax696206.NeutralityEquations
end Lax696206.NeutralityEquations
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

end Lax696206.RunningExample
end

-- Lax696206.PathWeights
section
namespace Lax696206.PathWeights
end Lax696206.PathWeights
end

-- Lax696206.Values
section
namespace Lax696206.Values
end Lax696206.Values
end

-- Lax696206.WiringAndCalibrationAreNeeded
section
namespace Lax696206.WiringAndCalibrationAreNeeded

open Lax696206.Systems Lax696206.Solutions Lax696206.RunningExample Lax696206.WiringEquations
  Lax696206.Gadgets Lax696206.SixLists Lax696206.RootLists Lax696206.Blocks
  Lax696206.PathWeights Lax696206.NeutralityEquations Lax696206.Values

/-- The system with `Y = {e, x}`, the single equation `xx = x`, and `t = x`. -/
def idempotentSystem : System Var where
  unit := Var.e
  eqs := {(Var.x, Var.x, Var.x)}
  marked := Var.x

/-- The system with the single equation `xx = x` and `t = x` has no solution. -/
axiom not_hasSolution_idempotentSystem : ¬ HasSolutionInFiniteGroup idempotentSystem

end Lax696206.WiringAndCalibrationAreNeeded
end
