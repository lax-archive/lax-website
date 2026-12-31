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
import Mathlib.Data.Nat.Bitwise
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Nat.Log
import Mathlib.Data.Nat.Pairing
import Mathlib.Data.Rat.Floor
import Mathlib.Data.Real.Archimedean
import Mathlib.Data.Set.Basic
import Mathlib.Data.Set.Card
import Mathlib.SetTheory.Cardinal.Finite
import Mathlib.Tactic.DeriveFintype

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

-- Lax213208.RunningTime
section
namespace Lax213208.RunningTime
end Lax213208.RunningTime
end

-- Lax633021.GraphClasses
section
namespace Lax633021
end Lax633021

namespace Lax633021.GraphClasses
end Lax633021.GraphClasses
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

-- Lax489179.Satisfiability
section
namespace Lax489179.Satisfiability

def encodeNat (n : ℕ) : List Bool := List.replicate n true ++ [false]

end Lax489179.Satisfiability
end

-- Lax489179.TuringMachine
section
namespace Lax489179.TuringMachine
end Lax489179.TuringMachine
end

-- Lax633021.WeakETH
section
namespace Lax633021
end Lax633021
end

-- Lax633021.MISReduction
section
namespace Lax633021.MISReduction
end Lax633021.MISReduction
end

-- Lax633021.StackMachine
section
namespace Lax633021.StackMachine

open Lax489179.TuringMachine

abbrev Word := List Bool

inductive Op (Q A : Type)
  | jump (q : Q)
  | push (i : ℕ) (b : Bool) (q : Q)
  | pop (i : ℕ) (k : Option Bool → Q)
  | ret (a : A)

structure Code (A : Type) where
  Q : Type
  [finite : Fintype Q]
  start : Q
  instr : Q → Op Q A

attribute [instance] Code.finite

variable {A : Type}

end Lax633021.StackMachine
end

-- Lax633021.BitComputations
section
namespace Lax633021.BitComputations
end Lax633021.BitComputations
end

-- Lax633021.UnitCall
section
namespace Lax633021.UnitCall

open Lax633021 WeightedIndependentSet GraphClasses MISReduction

open Lax213208.Programs Lax213208.AlgorithmInput Lax213208.RunningTime

open Lax489179.Satisfiability BitComputations StackMachine

open scoped Classical

noncomputable def adjacency (x : Instance) : Word :=
  (List.ofFn fun i => List.ofFn fun j => decide (x.graph.Adj i j)).flatten

noncomputable def request (x : Instance) := encodeNat x.order ++ adjacency x

end Lax633021.UnitCall
end
