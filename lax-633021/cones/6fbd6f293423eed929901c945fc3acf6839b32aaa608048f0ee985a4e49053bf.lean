-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Maps
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Fin.Basic
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Int.Basic
import Mathlib.Data.List.Basic
import Mathlib.Data.List.OfFn
import Mathlib.Data.NNReal.Basic
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Nat.Log
import Mathlib.Data.Nat.Pairing
import Mathlib.Data.Rat.Floor
import Mathlib.Data.Real.Archimedean
import Mathlib.Data.Set.Basic
import Mathlib.Data.Set.Card
import Mathlib.SetTheory.Cardinal.Finite
import Mathlib.Tactic.DeriveFintype

-- Lax213208.RApproximation
section
namespace Lax213208.RApproximation
end Lax213208.RApproximation
end

-- Lax213208.RunningTime
section
namespace Lax213208.RunningTime
end Lax213208.RunningTime
end

-- Lax633021.GraphClasses
section
namespace Lax633021.GraphClasses

/-- A class of finite simple graphs, represented on numbered vertex sets. -/
abbrev GraphClass := (n : ℕ) → Set (SimpleGraph (Fin n))

end Lax633021.GraphClasses
end

-- Lax633021.PowerClasses
section
namespace Lax633021.PowerClasses
end Lax633021.PowerClasses
end

-- Lax633021.Amplification
section
namespace Lax633021.Amplification
end Lax633021.Amplification
end

-- Lax633021.WeightedIndependentSet
section
namespace Lax633021.WeightedIndependentSet

/-- A finite graph with rational vertex weights. -/
structure Instance where
  order : ℕ
  graph : SimpleGraph (Fin order)
  weights : Fin order → ℚ

end Lax633021.WeightedIndependentSet
end

-- Lax633021.WeakETH
section
namespace Lax633021
end Lax633021

namespace Lax633021.WeakETH
end Lax633021.WeakETH
end

-- Lax633021.MISReduction
section
namespace Lax633021.MISReduction

open PowerClasses Amplification WeakETH Lax633021 Lax633021.GraphClasses

open Lax213208.RApproximation Lax213208.RunningTime

def unitInstances (C : GraphClass) : Set WeightedIndependentSet.Instance :=
  {x | x.graph ∈ C x.order ∧ ∀ v, x.weights v = 1}

end Lax633021.MISReduction
end
