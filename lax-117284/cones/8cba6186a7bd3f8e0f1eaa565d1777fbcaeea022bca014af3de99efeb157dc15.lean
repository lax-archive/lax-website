-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Card
import Mathlib.Data.List.Basic
import Mathlib.Data.Set.Basic

-- Lax434930.PolynomialTime
section
namespace Lax434930.PolynomialTime

/-- A finite binary string. -/
abbrev Word := List Bool

end Lax434930.PolynomialTime
end

-- Lax429075.CNF
section
namespace Lax429075.CNF
end Lax429075.CNF
end

-- Lax429075.Encoding
section
namespace Lax429075.Encoding
end Lax429075.Encoding
end

-- Lax117284.TwoSatCNF
section
namespace Lax117284.TwoSatCNF
end Lax117284.TwoSatCNF
end

-- Lax808846.Ram
section
namespace Lax808846.Ram
end Lax808846.Ram
end

-- Lax808846.RamComputes
section
namespace Lax808846.RamComputes
end Lax808846.RamComputes
end

-- Lax117284.TwoSatRunningTime
section
namespace Lax117284.TwoSatRunningTime

open Lax429075.CNF Lax429075.Encoding Lax434930.PolynomialTime Lax117284.TwoSatCNF

open Lax808846.Ram Lax808846.RamComputes

/-- A list of numbers as a binary word: which entries are nonzero. -/
def bitsOf (x : List ℕ) : Word := x.map fun n => decide (n ≠ 0)

end Lax117284.TwoSatRunningTime
end
