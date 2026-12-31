-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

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
import Mathlib.Data.Nat.Factorial.Basic
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Nat.Log
import Mathlib.Data.Nat.Pairing
import Mathlib.Data.Rat.Floor
import Mathlib.Data.Real.Archimedean
import Mathlib.Data.Set.Basic
import Mathlib.Data.Set.Card
import Mathlib.LinearAlgebra.Lagrange
import Mathlib.Logic.Equiv.Defs
import Mathlib.Logic.Equiv.Fin.Basic
import Mathlib.SetTheory.Cardinal.Finite
import Mathlib.Tactic.DeriveFintype

-- Lax489179.Satisfiability
section
namespace Lax489179.Satisfiability
end Lax489179.Satisfiability
end

-- Lax633021.ClauseTriangles
section
namespace Lax633021.ClauseTriangles
end Lax633021.ClauseTriangles
end

-- Lax633021.WeakETH
section
namespace Lax633021.WeakETH
end Lax633021.WeakETH
end

-- Lax633021.GapTest
section
namespace Lax633021.GapTest
end Lax633021.GapTest
end

-- Lax633021.BooleanBlocks
section
namespace Lax633021.BooleanBlocks

variable {U K : Type}

def cost (q : ℕ) := (q+1)^3

end Lax633021.BooleanBlocks
end

-- Lax633021.ClauseLayout
section
namespace Lax633021.ClauseLayout
end Lax633021.ClauseLayout
end

-- Lax633021.TensorTest
section
namespace Lax633021.TensorTest

open Polynomial

open scoped Classical

variable {X K : Type} [Field K] {d : ℕ}

variable [Fintype X]

def loss (d : ℕ) := 2 ^ (3 * d * d)

end Lax633021.TensorTest
end

-- Lax633021.GridIdentities
section
namespace Lax633021.GridIdentities
end Lax633021.GridIdentities
end

-- Lax633021.GridGap
section
namespace Lax633021.GridGap

open TensorTest GridIdentities

open scoped Classical

variable {X K I J : Type} [Field K] {d : ℕ}

variable [Fintype X]

variable [Fintype I] [Fintype J]

def factor (q d L : ℕ) := 2^d*((L+d+q)*loss d+1)

end Lax633021.GridGap
end

-- Lax633021.GridSwitch
section
namespace Lax633021.GridSwitch
end Lax633021.GridSwitch
end

-- Lax633021.FormulaGrid
section
namespace Lax633021.FormulaGrid
end Lax633021.FormulaGrid
end

-- Lax633021.LineChecks
section
namespace Lax633021.LineChecks
end Lax633021.LineChecks
end

-- Lax633021.PointChecks
section
namespace Lax633021.PointChecks

open LineChecks FormulaGrid GridGap GridSwitch TensorTest ClauseLayout

open ClauseTriangles Lax489179.Satisfiability

variable {X K I J : Type} [Field K] {d : ℕ}

def charge (q d m t : ℕ) :=
  let area := 3^d*q^2
  m*area + t*(d*area+1+d*q)

def loss (q d : ℕ) :=
  factor q d (3+q^2) * charge q d (1+3*(2*d+1)) (6+3*(2*d))

end Lax633021.PointChecks
end

-- Lax633021.LocalBlocks
section
namespace Lax633021.LocalBlocks

open TensorTest GridGap GridSwitch FormulaGrid PointChecks BooleanBlocks

open scoped Classical

variable {X K : Type} {d : ℕ}

variable [Field K] [Fintype K]

def addends (s b : ℕ) := 1+s*(b+1)

def readSize (k : ℕ) := addends k 1

def compareSize (k a b : ℕ) := cost k*(a+b+1)+1

def lineSize (d q k : ℕ) :=
  d*(q*compareSize k (readSize k) (addends q (readSize k+2)))

def equationSize (q k : ℕ) :=
  5*readSize k + 10 + addends q (readSize k+2)

def blockSize (d q k : ℕ) :=
  (1+3*(2*d+1))*lineSize d q k + (6+3*(2*d))*
    (d*lineSize d q k +
      (compareSize k (equationSize q k) (addends d (readSize k)) +
        d*(q*compareSize k (readSize k) 1)))

end Lax633021.LocalBlocks
end

-- Lax633021.GridCNF
section
namespace Lax633021.GridCNF

open LocalBlocks ClauseTriangles Lax489179.Satisfiability

def rows (d q k : ℕ) := blockSize d q k+1

def degree (d q k : ℕ) := (1+d*q)*rows d q k

def inverse (d q k : ℕ) := rows d q k * PointChecks.loss q d

end Lax633021.GridCNF
end

-- Lax633021.GridScale
section
namespace Lax633021.GridScale
end Lax633021.GridScale
end

-- Lax633021.WeakGap
section
namespace Lax633021.WeakGap

open GridScale GridCNF ClauseTriangles GapTest WeakETH Lax489179.Satisfiability

def occurrence (d q : ℕ) := degree d q q

def denominator (d q : ℕ) := inverse d q q + 2

def multiple (R d q : ℕ) :=
  (R+1)*(3*(2+3*occurrence d q)+1)*denominator d q

end Lax633021.WeakGap
end
