-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Nat.Basic

-- Lax610153.BitTree
section
namespace Lax610153.BitTree
end Lax610153.BitTree
end

-- Lax610153.BitStacks
section
namespace Lax610153.BitStacks

open Lax610153.BitTree

inductive Stack where
  | main
  | left
  | right
  | count
  deriving DecidableEq, Repr

abbrev Config := Stack → List Bool

def Config.set (s : Config) (r : Stack) (x : List Bool) : Config :=
  fun q => if q = r then x else s q

end Lax610153.BitStacks

namespace Lax610153.BitStacks

end Lax610153.BitStacks
end
