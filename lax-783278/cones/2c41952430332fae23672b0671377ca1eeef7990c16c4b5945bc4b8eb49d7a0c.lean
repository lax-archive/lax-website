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

-- Lax783278.ArcKayles
section
namespace Lax783278.ArcKayles
end Lax783278.ArcKayles
end

-- Lax783278.PositiveCNF
section
namespace Lax783278.PositiveCNF
end Lax783278.PositiveCNF
end

-- Lax783278.Construction
section
namespace Lax783278.Construction
end Lax783278.Construction
end

-- Lax783278.RegularPlay
section
namespace Lax783278.RegularPlay

open PositiveCNF Construction ArcKayles

def SameEdge (u w x z : ℕ) : Prop := (u = x ∧ w = z) ∨ (u = z ∧ w = x)

end Lax783278.RegularPlay
end
