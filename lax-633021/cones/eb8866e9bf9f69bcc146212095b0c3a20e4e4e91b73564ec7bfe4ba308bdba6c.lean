-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.Monoid.Unbundled.WithTop
import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Analysis.Convex.Hull
import Mathlib.Analysis.SpecialFunctions.Log.Base
import Mathlib.Analysis.SpecialFunctions.Log.NegMulLog
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Connectivity.Connected
import Mathlib.Combinatorics.SimpleGraph.Maps
import Mathlib.Combinatorics.SimpleGraph.Sum
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Finset.Lattice.Fold
import Mathlib.Data.Finset.Max
import Mathlib.Data.Finset.Sigma
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.List.Basic
import Mathlib.Data.List.OfFn
import Mathlib.Data.NNReal.Basic
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Nat.Log
import Mathlib.Data.Nat.Pairing
import Mathlib.Data.Rat.Defs
import Mathlib.Data.Rat.Floor
import Mathlib.Data.Real.Archimedean
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Basic
import Mathlib.Data.Set.Card
import Mathlib.Tactic.DeriveFintype

-- Lax633021.CMSO
section
namespace Lax633021.CMSO
end Lax633021.CMSO
end

-- Lax213208.OptimizationProblem
section
namespace Lax213208.OptimizationProblem
end Lax213208.OptimizationProblem
end

-- Lax633021.GraphClasses
section
namespace Lax633021.GraphClasses
end Lax633021.GraphClasses
end

-- Lax633021.WeightedIndependentSet
section
namespace Lax633021.WeightedIndependentSet
end Lax633021.WeightedIndependentSet
end

-- Lax633021.InducedSubgraph
section
namespace Lax633021.InducedSubgraph
end Lax633021.InducedSubgraph
end

-- Lax633021.PositiveSupport
section
namespace Lax633021.PositiveSupport
end Lax633021.PositiveSupport
end

-- Lax213208.AlgorithmInput
section
namespace Lax213208.AlgorithmInput
end Lax213208.AlgorithmInput
end

-- Lax213208.Programs
section
namespace Lax213208.Programs
end Lax213208.Programs
end

-- Lax633021.EdgeSublinearSeparators
section
namespace Lax633021.EdgeSublinearSeparators
end Lax633021.EdgeSublinearSeparators
end

-- Lax633021.RecursionDepth
section
namespace Lax633021.RecursionDepth
end Lax633021.RecursionDepth
end

-- Lax633021.WeightRounding
section
namespace Lax633021.WeightRounding
end Lax633021.WeightRounding
end

-- Lax633021.RoundedTargets
section
namespace Lax633021.RoundedTargets
end Lax633021.RoundedTargets
end

-- Lax633021.WeightedTrace
section
namespace Lax633021.WeightedTrace
end Lax633021.WeightedTrace
end

-- Lax633021.WeightedMachine
section
namespace Lax633021.WeightedMachine

open CMSO InducedSubgraph RoundedTargets PositiveSupport WeightedTrace

open Lax633021.GraphClasses Lax633021.EdgeSublinearSeparators

open Lax633021.WeightedIndependentSet Lax633021.WeightRounding Lax633021.RecursionDepth

open Lax213208.Programs Lax213208.AlgorithmInput Lax213208.OptimizationProblem

def budget (c d N : ℕ) :=
  let L := Nat.log2 (N + 2) + 1
  let e := (c + 1) * L ^ (d + 1)
  ((N + 2) ^ e * 2 ^ (e ^ 2)) ^ (3 * L)

end Lax633021.WeightedMachine
end
