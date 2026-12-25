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

-- Lax238815.EqualConstants
section
namespace Lax238815.EqualConstants
end Lax238815.EqualConstants
end

-- Lax238815.ConstantElimination
section
namespace Lax238815.ConstantElimination

open Lax238815.Syntax Lax238815.Semantics Lax238815.OrderedStructures

open Lax238815.FaithfulSteps Lax238815.EqualConstants

variable {ν κ : Type}

/-- A term with the constant `c` replaced by the variable `u`. -/
def replTerm [DecidableEq κ] (c : κ) (u : Var) : Term κ → Term κ
  | .var v => .var v
  | .const d => if d = c then .var u else .const d

end Lax238815.ConstantElimination
end
