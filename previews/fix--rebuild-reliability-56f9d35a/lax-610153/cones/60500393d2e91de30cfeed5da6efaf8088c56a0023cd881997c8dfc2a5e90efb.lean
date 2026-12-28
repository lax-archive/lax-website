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

inductive Test where
  | nonempty
  | topTrue
  deriving DecidableEq, Repr

inductive Code where
  | skip
  | push (r : Stack) (b : Bool)
  | pop (r : Stack)
  | seq (first next : Code)
  | branch (r : Stack) (test : Test) (yes no : Code)
  | iterate (body : Code) (r : Stack) (test : Test) (next : Code)
  deriving Repr

def loopBody (body : Code) : Code := .seq body (.pop .main)

def trueFlag : Code := .seq (.pop .main) (.seq (.pop .main) (.pop .main))

def loopScan (body : Code) : Code := .iterate (loopBody body) .main .topTrue trueFlag

end Lax610153.BitStacks

namespace Lax610153.BitStacks

end Lax610153.BitStacks
end
