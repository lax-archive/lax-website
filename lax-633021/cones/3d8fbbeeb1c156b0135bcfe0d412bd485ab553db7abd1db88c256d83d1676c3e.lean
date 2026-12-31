-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Group.Defs
import Mathlib.Analysis.Convex.Hull
import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Sum
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Finite.Sum
import Mathlib.Data.Finset.Sort
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Card

-- Lax633021.CMSO
section
namespace Lax633021.CMSO
end Lax633021.CMSO
end

-- Lax633021.InterfaceTypes
section
namespace Lax633021.InterfaceTypes

open CMSO

structure Side (b : ℕ) where
  V : Type
  [finite : Finite V]
  vertex : V → Prop
  incident : V → V → Prop
  mark : V → Fin b → Prop

attribute [instance] Side.finite

variable {b : ℕ}

end Lax633021.InterfaceTypes
end

-- Lax633021.BoundaryPieces
section
namespace Lax633021.BoundaryPieces

open CMSO

structure Piece (b : ℕ) where
  V : Type
  [finite : Finite V]
  graph : SimpleGraph V
  label : Fin b ↪ V

attribute [instance] Piece.finite

variable {b : ℕ}

end Lax633021.BoundaryPieces
end

-- Lax633021.LinearPieces
section
namespace Lax633021.LinearPieces
end Lax633021.LinearPieces
end

-- Lax633021.BoundaryTables
section
namespace Lax633021.BoundaryTables

open BoundaryPieces LinearPieces CMSO

structure Context (b : ℕ) where
  V : Type
  [finite : Finite V]
  graph : SimpleGraph V
  edges : Fin b → V → Prop

attribute [instance] Context.finite

variable {b m : ℕ}

end Lax633021.BoundaryTables
end

-- Lax633021.ComponentTable
section
namespace Lax633021.ComponentTable
end Lax633021.ComponentTable
end

-- Lax633021.GraphTables
section
namespace Lax633021.GraphTables
end Lax633021.GraphTables
end

-- Lax633021.ShallowSets
section
namespace Lax633021.ShallowSets
end Lax633021.ShallowSets
end

-- Lax633021.BoundaryLabels
section
namespace Lax633021.BoundaryLabels

open GraphTables BoundaryTables ComponentTable CMSO LinearPieces ShallowSets

variable {n : ℕ}

def step (c b : ℕ) := b + (2^((c*b+b+1)^2) + 1)

def limit (c : ℕ) : ℕ → ℕ → ℕ
  | 0, b => b
  | h+1, b => limit c h (step c b)

end Lax633021.BoundaryLabels
end
