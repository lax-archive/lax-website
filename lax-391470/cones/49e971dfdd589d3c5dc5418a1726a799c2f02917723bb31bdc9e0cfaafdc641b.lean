-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Real.Basic

-- Lax391470.AuxiliaryProblem
section
namespace Lax391470.AuxiliaryProblem
end Lax391470.AuxiliaryProblem
end

-- Lax429075.CNF
section
namespace Lax429075.CNF

structure Literal where
  index : ℕ
  positive : Bool
  deriving DecidableEq

abbrev Clause := List Literal

abbrev Formula := List Clause

end Lax429075.CNF
end

-- Lax391470.SatConstruction
section
namespace Lax391470.SatConstruction

open Lax391470.AuxiliaryProblem Lax429075.CNF

variable (p q : ℕ) (F : Formula)

/-- The number `n` of variables: one more than the largest index occurring in `F`, and
`1` if no literal occurs. -/
def numVars : ℕ := (F.flatMap id).foldr (fun l n => max (l.index + 1) n) 1

/-- The number `m` of clauses. -/
def numClauses : ℕ := F.length

/-- The number of ordinary jobs: three for every section, and the `2m` unconnected
pending jobs. -/
def numOrdinary : ℕ := 6 * numVars F + 2 * numClauses F

end Lax391470.SatConstruction
end
