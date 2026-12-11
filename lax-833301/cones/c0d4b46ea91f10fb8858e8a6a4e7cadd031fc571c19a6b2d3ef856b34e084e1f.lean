-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Maps
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Nat.Log
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Card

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
end Lax833301.PathBags
end

-- Lax434930.PolynomialTime
section
namespace Lax434930.PolynomialTime
end Lax434930.PolynomialTime
end

-- Lax833301.Instances
section
namespace Lax833301.Instances
end Lax833301.Instances
end

-- Lax833301.ThreePartition
section
namespace Lax833301.ThreePartition
end Lax833301.ThreePartition
end

-- Lax833301.Tracks
section
namespace Lax833301.Tracks
end Lax833301.Tracks
end

-- Lax833301.SkeletonOutput
section
namespace Lax833301.SkeletonOutput

open Schedules Expansion Realization ThreePartition Tracks Instances PathBags

open Lax183560.PathDecomposition Lax434930.PolynomialTime

noncomputable def preimageBag {V : Type} {n : ℕ} (e : Fin n ≃ V) (S : Finset V) : Finset (Fin n) := by
  classical exact Finset.univ.filter (fun v => e v ∈ S)

end Lax833301.SkeletonOutput
end
