-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Group.Defs
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Maps
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Fin.Basic
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.List.Basic
import Mathlib.Data.Nat.Factorial.Basic
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card
import Mathlib.LinearAlgebra.Lagrange
import Mathlib.Logic.Equiv.Defs
import Mathlib.Logic.Equiv.Fin.Basic

-- Lax633021.BooleanBlocks
section
namespace Lax633021.BooleanBlocks
end Lax633021.BooleanBlocks
end

-- Lax633021.TensorTest
section
namespace Lax633021.TensorTest

open Polynomial

open scoped Classical

abbrev Grid (X : Type) : ℕ → Type
  | 0 => Unit
  | d+1 => X × Grid X d

variable {X K : Type} [Field K] {d : ℕ}

variable [Fintype X]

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

def fix : (d : ℕ) → Fin d → X → Grid X d → Grid X d
  | 0, i, _, _ => Fin.elim0 i
  | d+1, i, a, z => Fin.cases (a,z.2) (fun j => (z.1,fix d j a z.2)) i

variable [Fintype X]

variable [Fintype I] [Fintype J]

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

-- Lax633021.PointChecks
section
namespace Lax633021.PointChecks
end Lax633021.PointChecks
end

-- Lax633021.LocalBlocks
section
namespace Lax633021.LocalBlocks

open TensorTest GridGap GridSwitch FormulaGrid PointChecks BooleanBlocks

open scoped Classical

variable {X K : Type} {d : ℕ}

def Near (z p : Grid X d) := p = z ∨ ∃ i a, p = fix d i a z

variable [Field K] [Fintype K]

end Lax633021.LocalBlocks
end
