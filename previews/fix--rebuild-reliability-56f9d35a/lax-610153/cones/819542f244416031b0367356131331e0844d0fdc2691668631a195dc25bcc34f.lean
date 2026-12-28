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

inductive Test where
  | nonempty
  | topTrue
  deriving DecidableEq, Repr

def Test.check (test : Test) : List Bool → Bool
  | [] => false
  | b :: _ => match test with
    | .nonempty => true
    | .topTrue => b

inductive Code where
  | skip
  | push (r : Stack) (b : Bool)
  | pop (r : Stack)
  | seq (first next : Code)
  | branch (r : Stack) (test : Test) (yes no : Code)
  | iterate (body : Code) (r : Stack) (test : Test) (next : Code)
  deriving Repr

/-- An iteration executes its body, tests a stack, and on success executes
the continuation before repeating. An empty pop has no execution. -/
inductive Runs : Code → Config → Config → ℕ → Prop where
  | skip (s : Config) : Runs .skip s s 0
  | push (s : Config) (r : Stack) (b : Bool) :
      Runs (.push r b) s (s.set r (b :: s r)) 1
  | pop {s : Config} {r : Stack} {b : Bool} {rest : List Bool} (h : s r = b :: rest) :
      Runs (.pop r) s (s.set r rest) 1
  | seq {first next : Code} {s mid out : Config} {i j : ℕ} :
      Runs first s mid i → Runs next mid out j → Runs (.seq first next) s out (i+j)
  | yes {r : Stack} {test : Test} {yes no : Code} {s out : Config} {i : ℕ} :
      test.check (s r) = true → Runs yes s out i → Runs (.branch r test yes no) s out (i+1)
  | no {r : Stack} {test : Test} {yes no : Code} {s out : Config} {i : ℕ} :
      test.check (s r) = false → Runs no s out i → Runs (.branch r test yes no) s out (i+1)
  | stop {body next : Code} {r : Stack} {test : Test} {s out : Config} {i : ℕ} :
      Runs body s out i → test.check (out r) = false → Runs (.iterate body r test next) s out (i+1)
  | more {body next : Code} {r : Stack} {test : Test} {s mid step out : Config} {i j k : ℕ} :
      Runs body s mid i → test.check (mid r) = true → Runs next mid step j →
      Runs (.iterate body r test next) step out k → Runs (.iterate body r test next) s out (i+j+k+1)

end Lax610153.BitStacks

namespace Lax610153.BitStacks

end Lax610153.BitStacks
end
