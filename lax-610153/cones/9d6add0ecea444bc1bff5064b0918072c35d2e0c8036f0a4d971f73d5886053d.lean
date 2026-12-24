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
import Mathlib.Data.List.Lex
import Mathlib.Data.Prod.Lex
import Mathlib.Data.Rat.Cast.Order
import Mathlib.Data.Rat.Floor
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Card
import Mathlib.Order.Interval.Set.Disjoint
import Mathlib.Topology.Connected.Basic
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

open Lax610153.Ranking

abbrev Point := ℝ × ℝ

abbrev Region := Set Point

variable {n : ℕ}

end Lax610153.Definitions
end

-- Lax610153.Regions
section
namespace Lax610153.Regions

open Lax610153.Ranking Lax610153.Definitions

def offset (p t : ℝ) (positive : Bool) : ℝ := if positive then p + t else p - t

end Lax610153.Regions
end

-- Lax610153.LinkChains
section
namespace Lax610153.LinkChains
end Lax610153.LinkChains
end

-- Lax610153.BoundaryRays
section
noncomputable section

namespace Lax610153.BoundaryRays

open Lax610153.Definitions Lax610153.Regions Lax610153.LinkChains

def ray (p : Point) (vertical positive : Bool) (t : ℝ) : Point :=
  if vertical then (p.1,offset p.2 t positive) else (offset p.1 t positive,p.2)

def germ (P : Region) (p : Point) (v s : Bool) : Prop :=
  ∃ δ : ℝ, 0 < δ ∧ ∀ t ∈ Set.Ioo 0 δ, ray p v s t ∈ P

end Lax610153.BoundaryRays
end
