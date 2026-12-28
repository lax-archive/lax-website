-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Lattice.Fold
import Mathlib.Data.List.FinRange
import Mathlib.Data.Nat.Bits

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

-- Lax470956.SatVariant
section
namespace Lax470956.SatVariant

open Lax429075.CNF Lax434930.PolynomialTime

/-- The number of occurrences of the variable `i` in the formula `F`. -/
def occurrences (F : Formula) (i : ℕ) : ℕ :=
  (F.flatMap fun C => C.filter fun l => l.index == i).length

/-- The variables occurring in `F`. -/
def occurringVars (F : Formula) : List ℕ := (F.flatMap id).map Literal.index

/-- `F` is a *(3,4)* formula: every clause has exactly three literals, and every variable
occurs at most four times. -/
def Exact34 (F : Formula) : Prop :=
  (∀ C ∈ F, C.length = 3) ∧ ∀ i ∈ occurringVars F, occurrences F i ≤ 4

end Lax470956.SatVariant
end
