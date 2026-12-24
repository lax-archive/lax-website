-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Data.Fin.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Pairwise
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Finset.Prod
import Mathlib.Data.Finset.Sort
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Int.Interval
import Mathlib.Data.List.Lex
import Mathlib.Data.Prod.Lex
import Mathlib.Data.Rat.Cast.Order
import Mathlib.Data.Rat.Floor
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Card
import Mathlib.Logic.Relation
import Mathlib.Order.Interval.Set.Disjoint
import Mathlib.Topology.Instances.Real.Lemmas
import Mathlib.Topology.Order.DenselyOrdered

-- Lax610153.Ranking
section
namespace Lax610153.Ranking
end Lax610153.Ranking
end

-- Lax610153.Definitions
section
namespace Lax610153.Definitions
end Lax610153.Definitions
end

-- Lax610153.DynamicProgram
section
namespace Lax610153.DynamicProgram
end Lax610153.DynamicProgram
end

-- Lax610153.Regions
section
namespace Lax610153.Regions
end Lax610153.Regions
end

-- Lax610153.CellGrid
section
namespace Lax610153.CellGrid

open Lax610153.Definitions Lax610153.Regions Lax610153.Ranking

abbrev Site := ℤ × ℤ

end Lax610153.CellGrid
end

-- Lax610153.GridIndex
section
namespace Lax610153.GridIndex
end Lax610153.GridIndex
end

-- Lax610153.PlaneNet
section
noncomputable section

namespace Lax610153.PlaneNet

open Lax610153.CellGrid Lax610153.GridIndex Lax610153.Definitions

open scoped Classical

def west (p : Site) : Site := (p.1-1,p.2)

def south (p : Site) : Site := (p.1,p.2-1)

end Lax610153.PlaneNet
end

-- Lax610153.GridDescriptions
section
namespace Lax610153.GridDescriptions

open Lax610153.Definitions Lax610153.Regions Lax610153.Ranking Lax610153.CellGrid

open Lax610153.PlaneNet Lax610153.DynamicProgram

def scale (n : ℕ) : ℤ := (n:ℤ)+1

def lower (n : ℕ) : ℤ := -(scale n)

def upper (n : ℕ) : ℤ := (2*n:ℤ)*scale n

def block (a b : ℤ) : Finset ℤ :=
  (Finset.range (b+1-a).toNat).image fun j : ℕ => a+(j:ℤ)

def nodes (n : ℕ) : Finset Site :=
  (block (lower n) (upper n)).product (block (lower n) (upper n))

def bit (U : Finset Site) (p : Site) : ℤ := if p ∈ U then 1 else 0

def change (U : Finset Site) (p : Site) : ℤ :=
  (bit U p - bit U (west p)) - (bit U (south p) - bit U (west (south p)))

abbrev Code := Finset (Site × ℤ)

def encode (n : ℕ) (U : Finset Site) : Code :=
  ((nodes n).filter fun p => change U p ≠ 0).image fun p => (p,change U p)

end Lax610153.GridDescriptions
end
