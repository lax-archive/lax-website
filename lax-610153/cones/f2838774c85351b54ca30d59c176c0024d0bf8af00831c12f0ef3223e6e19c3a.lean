-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finset.Basic
import Mathlib.Data.List.Dedup
import Mathlib.Data.Nat.Basic
import Mathlib.Data.Nat.Log

-- Lax610153.BitTree
section
namespace Lax610153.BitTree

inductive T where
  | z
  | p (a b : T)
  deriving DecidableEq, Repr

end Lax610153.BitTree
end

-- Lax610153.Computing
section
namespace Lax610153.Computing

open Lax610153.BitTree

class Data (A : Type) where
  Rep : A → T → Prop

export Data (Rep)

structure Bin where
  val : ℕ
  deriving DecidableEq, Repr

variable {I J : Type} {A : I → Type} [∀ i, Data (A i)]

end Lax610153.Computing

namespace Lax610153.Computing

open Lax610153.BitTree

end Lax610153.Computing

namespace Lax610153.Computing

end Lax610153.Computing
end
