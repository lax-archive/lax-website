-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finite.Prod
import Mathlib.Data.Finite.Sum
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card
import Mathlib.SetTheory.Cardinal.Finite

-- Lax434930.PolynomialTime
section
namespace Lax434930.PolynomialTime
end Lax434930.PolynomialTime
end

-- Lax956329.Instances
section
namespace Lax956329.Instances
end Lax956329.Instances
end

-- Lax956329.Hierarchy
section
namespace Lax956329.Hierarchy
end Lax956329.Hierarchy
end

-- Lax956329.CoverTowers
section
namespace Lax956329.CoverTowers
end Lax956329.CoverTowers
end

-- Lax956329.PortConstruction
section
namespace Lax956329.PortConstruction

open Instances Hierarchy CoverTowers Lax434930.PolynomialTime

/-- A path has $h+1$ ports and $2h+1$ vertices. -/
abbrev h : ℕ := 326

end Lax956329.PortConstruction
end
