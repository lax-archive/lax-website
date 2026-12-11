-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Card
import Mathlib.Logic.Relation

-- Lax429075.CNF
section
namespace Lax429075.CNF

structure Literal where
  index : ℕ
  positive : Bool
  deriving DecidableEq

end Lax429075.CNF
end

-- Lax117284.TwoSatImplicationGraph
section
namespace Lax117284.TwoSatImplicationGraph

open Lax429075.CNF

/-- The negative literal of the variable `x`. -/
def neg (x : ℕ) : Literal := ⟨x, false⟩

end Lax117284.TwoSatImplicationGraph
end
