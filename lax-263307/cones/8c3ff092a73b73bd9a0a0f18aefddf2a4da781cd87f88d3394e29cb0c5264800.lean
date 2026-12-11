-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Maps
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.List.OfFn
import Mathlib.Data.NNReal.Basic
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Nat.Pairing
import Mathlib.Data.Rat.Floor
import Mathlib.Data.Set.Basic
import Mathlib.Tactic.DeriveFintype

-- Lax213208.OptimizationProblem
section
namespace Lax213208.OptimizationProblem
end Lax213208.OptimizationProblem
end

-- Lax263307.GraphClasses
section
namespace Lax263307.GraphClasses
end Lax263307.GraphClasses
end

-- Lax263307.WeightedIndependentSet
section
namespace Lax263307.WeightedIndependentSet

/-- A finite graph with rational vertex weights. -/
structure Instance where
  order : ℕ
  graph : SimpleGraph (Fin order)
  weights : Fin order → ℚ

/-- A vertex set in an explicitly specified finite ambient set. -/
abbrev Solution := (n : ℕ) × Finset (Fin n)

end Lax263307.WeightedIndependentSet
end

-- Lax263307.MaxWeightIndependentSet
section
namespace Lax263307

open GraphClasses WeightedIndependentSet

open Lax213208.OptimizationProblem

namespace MaxWeightIndependentSet

/-- A feasible solution is an independent set of the instance graph. -/
def IsFeasible (x : Instance) (s : Solution) : Prop :=
  ∃ I : Finset (Fin x.order), s = ⟨x.order, I⟩ ∧
    x.graph.IsIndepSet (I : Set (Fin x.order))

end MaxWeightIndependentSet

end Lax263307
end
