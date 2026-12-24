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
end Lax610153.Regions
end

-- Lax610153.LinkChains
section
noncomputable section

namespace Lax610153.LinkChains

open Lax610153.Definitions

def trace (n : ℕ) (x : ℕ → Point) : Region :=
  {p | ∃ i < n, p ∈ Set.uIcc (x i) (x (i+1))}

end Lax610153.LinkChains
end

-- Lax610153.Corridors
section
noncomputable section

namespace Lax610153.Corridors

open Lax610153.Definitions Lax610153.Regions Lax610153.Ranking Lax610153.LinkChains

structure Corridor where
  a : ℝ
  b : ℝ
  c : ℝ
  d : ℝ
  u : ℝ
  v : ℝ
  w : ℝ
  ab : a < b
  bc : b < c
  cd : c < d
  uv : u < v
  vw : v < w

variable (e : Corridor)

def bend : ℕ → Point
  | 0 => (e.b,e.w)
  | 1 => (e.b,e.v)
  | 2 => (e.a,e.v)
  | 3 => (e.a,e.u)
  | 4 => (e.d,e.u)
  | 5 => (e.d,e.v)
  | 6 => (e.c,e.v)
  | _ => (e.c,e.w)

def wall : Region := trace 7 (bend e)

end Lax610153.Corridors
end
