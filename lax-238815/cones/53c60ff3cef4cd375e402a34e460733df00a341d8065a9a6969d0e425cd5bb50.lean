-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finset.Card
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Set.Card
import Mathlib.Data.Set.Lattice
import Mathlib.Logic.Function.Basic
import Mathlib.SetTheory.Cardinal.Finite

-- Lax238815.Syntax
section
namespace Lax238815.Syntax

/-- The two variables. -/
inductive Var
  | x
  | y
  deriving DecidableEq

/-- A term is a variable or a constant symbol. -/
inductive Term (κ : Type)
  | var (v : Var)
  | const (c : κ)

variable {ν κ : Type}

namespace Formula

end Formula

end Lax238815.Syntax
end

-- Lax238815.Semantics
section
namespace Lax238815.Semantics
end Lax238815.Semantics
end

-- Lax238815.OrderedStructures
section
namespace Lax238815.OrderedStructures
end Lax238815.OrderedStructures
end

-- Lax238815.FaithfulSteps
section
namespace Lax238815.FaithfulSteps
end Lax238815.FaithfulSteps
end

-- Lax238815.QuantifierElimination
section
namespace Lax238815.QuantifierElimination

open Lax238815.Syntax Lax238815.Semantics Lax238815.OrderedStructures

open Lax238815.FaithfulSteps

variable {ν κ : Type}

/-- The variable other than `v`. -/
def other : Var → Var
  | .x => .y
  | .y => .x

end Lax238815.QuantifierElimination
end

-- Lax238815.ScottNormalForm
section
namespace Lax238815.ScottNormalForm
end Lax238815.ScottNormalForm
end

-- Lax238815.Regrouping
section
namespace Lax238815.Regrouping

open Lax238815.Syntax Lax238815.Semantics Lax238815.OrderedStructures

open Lax238815.ScottNormalForm Lax238815.FaithfulSteps Lax238815.QuantifierElimination

variable {ν κ μ : Type}

/-- A term with the two variables swapped. -/
def swapTerm : Term κ → Term κ
  | .var v => .var (other v)
  | .const c => .const c

/-- A term with `y` replaced by `x`. -/
def diagTerm : Term κ → Term κ
  | .var _ => .var .x
  | .const c => .const c

end Lax238815.Regrouping
end
