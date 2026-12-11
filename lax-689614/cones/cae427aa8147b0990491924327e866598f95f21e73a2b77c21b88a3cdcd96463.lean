-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Prod
import Mathlib.Data.Fintype.Basic
import Mathlib.Order.ConditionallyCompleteLattice.Basic
import Mathlib.Order.Lattice.Nat

-- Lax689614.ArcKayles
section
namespace Lax689614.ArcKayles
end Lax689614.ArcKayles
end

-- Lax689614.PositiveCNF
section
namespace Lax689614.PositiveCNF
end Lax689614.PositiveCNF
end

-- Lax689614.Construction
section
namespace Lax689614.Construction
end Lax689614.Construction
end

-- Lax689614.RegularPlay
section
namespace Lax689614.RegularPlay

open PositiveCNF Construction ArcKayles

def SameEdge (u w x z : ℕ) : Prop := (u = x ∧ w = z) ∨ (u = z ∧ w = x)

end Lax689614.RegularPlay
end
