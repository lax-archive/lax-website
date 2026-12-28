-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Prod
import Mathlib.Data.Finset.Union
import Mathlib.Data.Fintype.Basic
import Mathlib.Logic.Function.Iterate
import Mathlib.Logic.Relation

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

-- Lax117284.TwoSatCNF
section
namespace Lax117284.TwoSatCNF
end Lax117284.TwoSatCNF
end

-- Lax117284.TwoSatImplicationGraph
section
namespace Lax117284.TwoSatImplicationGraph
end Lax117284.TwoSatImplicationGraph
end

-- Lax117284.TwoSatAlgorithm
section
namespace Lax117284.TwoSatAlgorithm

open Lax429075.CNF Lax117284.TwoSatCNF Lax117284.TwoSatImplicationGraph

/-- Every clause has one or two literals. -/
def widthOk (F : Formula) : Bool := F.all fun C => 1 ≤ C.length && C.length ≤ 2

end Lax117284.TwoSatAlgorithm
end
