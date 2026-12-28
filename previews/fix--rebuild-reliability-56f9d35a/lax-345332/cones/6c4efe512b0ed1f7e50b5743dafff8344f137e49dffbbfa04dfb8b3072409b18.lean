-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Computability.TuringMachine.Computable

-- Lax434930.PolynomialTime
section
namespace Lax434930.PolynomialTime
end Lax434930.PolynomialTime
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

-- Lax345332.ThreeFourSat
section
namespace Lax345332.ThreeFourSat

open Lax429075.CNF Lax434930.PolynomialTime

/-- The number of occurrences of the variable `i` in the formula `F`. -/
def occurrences (F : Formula) (i : ℕ) : ℕ :=
  (F.flatMap fun C => C.filter fun l => l.index == i).length

/-- `F` is a *(3,4)* formula: every clause has exactly three literals, and every variable
occurs at most four times. -/
def IsThreeFour (F : Formula) : Prop :=
  (∀ C ∈ F, C.length = 3) ∧ ∀ i, occurrences F i ≤ 4

end Lax345332.ThreeFourSat
end
