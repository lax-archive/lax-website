-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Connectivity.Connected
import Mathlib.Combinatorics.SimpleGraph.Maps
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.List.Basic
import Mathlib.Data.List.OfFn
import Mathlib.Data.NNReal.Basic
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Nat.Log
import Mathlib.Data.Nat.Pairing
import Mathlib.Data.Rat.Floor
import Mathlib.Data.Real.Archimedean
import Mathlib.Data.Set.Basic
import Mathlib.Data.Set.Card
import Mathlib.Tactic.DeriveFintype

-- Lax213208.OptimizationProblem
section
namespace Lax213208.OptimizationProblem
end Lax213208.OptimizationProblem
end

-- Lax213208.AlgorithmInput
section
namespace Lax213208.AlgorithmInput
end Lax213208.AlgorithmInput
end

-- Lax213208.Approximation
section
namespace Lax213208.Approximation
end Lax213208.Approximation
end

-- Lax213208.Programs
section
namespace Lax213208.Programs
end Lax213208.Programs
end

-- Lax633021.GraphClasses
section
namespace Lax633021
end Lax633021

namespace Lax633021.GraphClasses
end Lax633021.GraphClasses
end

-- Lax633021.EdgeSublinearSeparators
section
namespace Lax633021.EdgeSublinearSeparators
end Lax633021.EdgeSublinearSeparators
end

-- Lax633021.WeightedIndependentSet
section
namespace Lax633021
end Lax633021

namespace Lax633021.WeightedIndependentSet
end Lax633021.WeightedIndependentSet
end

-- Lax633021.MISClock
section
namespace Lax633021.MISClock

open Lax633021 GraphClasses EdgeSublinearSeparators WeightedIndependentSet

open Lax213208.Programs Lax213208.AlgorithmInput Lax213208.OptimizationProblem

open Lax213208.Approximation

def clock (a c d k N : ℕ) :=
  1000*(2^(c*((k+1)*(Nat.log2 (N+2)+1))^d)+c*(N+k+7)^d+N+k+a+100)

end Lax633021.MISClock
end
