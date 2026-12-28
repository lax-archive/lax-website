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

inductive Test where
  | nonempty
  | topTrue
  deriving DecidableEq, Repr

def Test.check (test : Test) : List Bool → Bool
  | [] => false
  | b :: _ => match test with
    | .nonempty => true
    | .topTrue => b

end Lax610153.BitStacks

namespace Lax610153.BitStacks

/-- Interpret a post-tested loop using the same fuel accounting as its
primitive operations. One unit is reserved for each test. -/
def executeIteration (body next : ℕ → Config → Option (Config × ℕ))
    (r : Stack) (test : Test) (fuel : ℕ) (s : Config) : Option (Config × ℕ) :=
  match fuel with
  | 0 => none
  | remaining+1 => do
    let (mid, i) ← body remaining s
    if test.check (mid r) then
      let (step, j) ← next (remaining-i) mid
      let (out, k) ← executeIteration body next r test (remaining-i-j) step
      return (out, i+j+k+1)
    else
      return (mid, i+1)
termination_by fuel
decreasing_by omega

end Lax610153.BitStacks
end
