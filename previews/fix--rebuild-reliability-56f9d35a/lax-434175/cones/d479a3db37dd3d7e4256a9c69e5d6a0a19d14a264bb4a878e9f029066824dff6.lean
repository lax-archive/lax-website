-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.NNRat.Defs

-- Lax434175.Kernels
section
namespace Lax434175.Kernels
end Lax434175.Kernels
end

-- Lax434175.Modules
section
namespace Lax434175.Modules
end Lax434175.Modules
end

-- Lax434175.Shops
section
namespace Lax434175.Shops

open Lax434175.Kernels Lax434175.Modules

structure Inst where
  jobs : ℕ
  machines : ℕ
  /-- The number of operations of a job. -/
  ops : Fin jobs → ℕ
  /-- The processing time of an operation. -/
  p : (j : Fin jobs) → Fin (ops j) → ℕ
  /-- The release date of a job. -/
  r : Fin jobs → ℕ

/-- Every job has exactly one operation per machine. -/
def OnePerMachine (x : Inst) : Prop :=
  ∀ j, x.ops j = x.machines

inductive ShopType
  | open
  | flow
  | job
  | flexibleFlow
  deriving DecidableEq

/-- The instances of a shop type. -/
def ShopType.holds : ShopType → Inst → Prop
  | .open, x => OnePerMachine x
  | .flow, x => OnePerMachine x
  | .job, _ => True
  | .flexibleFlow, x => ∀ j, x.ops j = 2

end Lax434175.Shops
end
