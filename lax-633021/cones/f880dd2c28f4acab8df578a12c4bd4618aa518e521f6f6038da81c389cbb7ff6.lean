-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.Field.ZMod
import Mathlib.Algebra.Group.Defs
import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Maps
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Fin.Basic
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Int.Basic
import Mathlib.Data.List.Basic
import Mathlib.Data.List.OfFn
import Mathlib.Data.NNReal.Basic
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Nat.Bitwise
import Mathlib.Data.Nat.Factorial.Basic
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Nat.Log
import Mathlib.Data.Nat.Pairing
import Mathlib.Data.Rat.Floor
import Mathlib.Data.Real.Archimedean
import Mathlib.Data.Set.Basic
import Mathlib.Data.Set.Card
import Mathlib.Data.ZMod.Basic
import Mathlib.LinearAlgebra.Lagrange
import Mathlib.Logic.Equiv.Defs
import Mathlib.Logic.Equiv.Fin.Basic
import Mathlib.SetTheory.Cardinal.Finite
import Mathlib.Tactic.DeriveFintype

-- Lax489179.TuringMachine
section
namespace Lax489179.TuringMachine
end Lax489179.TuringMachine
end

-- Lax633021.StackMachine
section
namespace Lax633021.StackMachine

open Lax489179.TuringMachine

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

-- Lax489179.Satisfiability
section
namespace Lax489179.Satisfiability
end Lax489179.Satisfiability
end

-- Lax633021.WeakETH
section
namespace Lax633021.WeakETH
end Lax633021.WeakETH
end

-- Lax633021.ClauseTriangles
section
namespace Lax633021.ClauseTriangles
end Lax633021.ClauseTriangles
end

-- Lax633021.LocalBlocks
section
namespace Lax633021.LocalBlocks
end Lax633021.LocalBlocks
end

-- Lax633021.GridCNF
section
namespace Lax633021.GridCNF

open LocalBlocks ClauseTriangles Lax489179.Satisfiability

def labels (d : ℕ) := (1+3*(2*d+1))+(6+3*(2*d))*d

end Lax633021.GridCNF
end

-- Lax633021.GridProgram
section
namespace Lax633021.GridProgram
end Lax633021.GridProgram
end

-- Lax633021.DenseBlocks
section
namespace Lax633021.DenseBlocks
end Lax633021.DenseBlocks
end

-- Lax633021.GridTranslation
section
namespace Lax633021.GridTranslation

open GridProgram GridCNF DenseBlocks LocalBlocks BitComputations WeakETH Lax489179.Satisfiability

def inputs (d q : ℕ) := labels d * ((1+d*q)*q)

end Lax633021.GridTranslation
end
