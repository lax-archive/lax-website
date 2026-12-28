-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Sum

-- Lax183560.PathDecomposition
section
namespace Lax183560.PathDecomposition
end Lax183560.PathDecomposition
end

-- Lax833301.Schedules
section
namespace Lax833301.Schedules

abbrev Kind := Fin 7

structure Template where
  Fixed : Type
  Probe : Type
  Blocker : Type
  [fixedFinite : Fintype Fixed]
  [probeFinite : Fintype Probe]
  [blockerFinite : Fintype Blocker]
  entry : Fixed
  exit : Fixed
  collector : Fixed
  opening : Blocker → Fixed
  closing : Blocker → Fixed
  color : Blocker → Kind
  test : Probe → Kind
  arc : Fixed ⊕ Probe → Fixed ⊕ Probe → Prop

attribute [instance] Template.fixedFinite Template.probeFinite Template.blockerFinite

end Lax833301.Schedules
end

-- Lax833301.Expansion
section
namespace Lax833301.Expansion
end Lax833301.Expansion
end

-- Lax833301.Realization
section
namespace Lax833301.Realization
end Lax833301.Realization
end

-- Lax833301.PathBags
section
namespace Lax833301.PathBags

open Schedules Expansion Realization Lax183560.PathDecomposition

/-- A bound for a bag expanded from $h$ skeleton vertices. -/
def sizeBound (d t h : ℕ) := 7^d*t + h*(2*t+t^2)*2^t

end Lax833301.PathBags
end
