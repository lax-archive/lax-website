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

/-- Execute stack code with a budget for its primitive operations.
Sequencing itself carries no charge. -/
def execute (fuel : ℕ) (p : Code) (s : Config) : Option (Config × ℕ) :=
  match p with
  | .skip => some (s,0)
  | .push r b =>
    match fuel with
    | 0 => none
    | _+1 => some (s.set r (b :: s r),1)
  | .pop r =>
    match fuel, s r with
    | _+1, _ :: tail => some (s.set r tail,1)
    | _, _ => none
  | .seq first next => do
    let (mid, i) ← execute fuel first s
    let (out, j) ← execute (fuel-i) next mid
    return (out, i+j)
  | .branch r test yes no =>
    match fuel with
    | 0 => none
    | remaining+1 => do
      let (out, i) ← if test.check (s r) then execute remaining yes s else execute remaining no s
      return (out, i+1)
  | .iterate body r test next =>
    executeIteration (fun budget => execute budget body) (fun budget => execute budget next) r test fuel s
termination_by structural p

end Lax610153.BitStacks
end
