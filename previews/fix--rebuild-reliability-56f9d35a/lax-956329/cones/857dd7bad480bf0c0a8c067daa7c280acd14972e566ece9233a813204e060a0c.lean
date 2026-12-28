-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Group.Fin.Basic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Card
import Mathlib.Logic.Equiv.Fin.Basic

-- Lax956329.Hierarchy
section
namespace Lax956329.Hierarchy
end Lax956329.Hierarchy
end

-- Lax956329.OneRound
section
namespace Lax956329.OneRound
end Lax956329.OneRound
end

-- Lax956329.OccurrenceLayout
section
namespace Lax956329.OccurrenceLayout

open Hierarchy OneRound

/-- The four local, four global, matching and identity generators are followed by their inverses. -/
def locals : Fin 4 → Fin 10 := ![0,1,6,7]

end Lax956329.OccurrenceLayout
end
