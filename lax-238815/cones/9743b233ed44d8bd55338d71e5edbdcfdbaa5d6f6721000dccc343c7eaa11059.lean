-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finset.Card
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Set.Card
import Mathlib.Data.Set.Lattice
import Mathlib.Logic.Function.Basic

-- Lax238815.Syntax
section
namespace Lax238815.Syntax

/-- The two variables. -/
inductive Var
  | x
  | y
  deriving DecidableEq

variable {ν κ : Type}

namespace Formula

end Formula

end Lax238815.Syntax
end

-- Lax238815.Semantics
section
namespace Lax238815.Semantics

open Lax238815.Syntax

variable {ν κ A : Type}

/-- The assignment `x ↦ a`, `y ↦ b`. -/
def asg (a b : A) : Var → A
  | .x => a
  | .y => b

namespace Struct

end Struct

end Lax238815.Semantics
end
