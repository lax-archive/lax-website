-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Prod.Lex
import Mathlib.Data.Rat.Cast.Order
import Mathlib.Data.Rat.Floor
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Card
import Mathlib.Logic.Relation
import Mathlib.Order.Hom.Basic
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

-- Lax610153.Spines
section
namespace Lax610153.Spines

open Lax610153.Definitions Lax610153.Ranking

structure Segment where
  vertical : Bool
  lo : ℝ
  hi : ℝ
  level : ℝ
  length_pos : lo < hi

def trace (a b c : ℝ) : Region := Set.Icc a b ×ˢ {c}

def points (s : Segment) : Region :=
  if s.vertical then {s.level} ×ˢ Set.Icc s.lo s.hi else trace s.lo s.hi s.level

variable {ι : Type}

end Lax610153.Spines
end

-- Lax610153.Combs
section
namespace Lax610153.Combs

open Lax610153.Definitions Lax610153.Ranking Lax610153.Spines

variable {ι : Type}

noncomputable def contacts (S : ι → Segment) (A : Finset ι) (s : Segment) : Finset ι := by
  classical
  exact A.filter fun i => ∃ p ∈ points s, p ∈ points (S i)

variable [DecidableEq ι]

end Lax610153.Combs
end

-- Lax610153.Regions
section
namespace Lax610153.Regions
end Lax610153.Regions
end

-- Lax610153.Extensions
section
namespace Lax610153.Extensions

open Lax610153.Definitions Lax610153.Ranking Lax610153.Spines

open Lax610153.Combs Lax610153.Regions

def along (s : Segment) (x : ℝ) : Point :=
  if s.vertical then (s.level, x) else (x, s.level)

end Lax610153.Extensions
end

-- Lax610153.Mixed
section
namespace Lax610153.Mixed
end Lax610153.Mixed
end

-- Lax610153.Sectors
section
namespace Lax610153.Sectors
end Lax610153.Sectors
end

-- Lax610153.Groups
section
namespace Lax610153.Groups
end Lax610153.Groups
end

-- Lax610153.Patterns
section
namespace Lax610153.Patterns
end Lax610153.Patterns
end

-- Lax610153.Atlas
section
namespace Lax610153.Atlas
end Lax610153.Atlas
end

-- Lax610153.Orders
section
namespace Lax610153.Orders
end Lax610153.Orders
end

-- Lax610153.Panels
section
namespace Lax610153.Panels
end Lax610153.Panels
end

-- Lax610153.PanelLemma
section
namespace Lax610153.PanelLemma
end Lax610153.PanelLemma
end

-- Lax610153.Shapes
section
namespace Lax610153.Shapes
end Lax610153.Shapes
end

-- Lax610153.ChainShapes
section
namespace Lax610153.ChainShapes
end Lax610153.ChainShapes
end

-- Lax610153.Sweeps
section
namespace Lax610153.Sweeps
end Lax610153.Sweeps
end

-- Lax610153.Transfer
section
namespace Lax610153.Transfer
end Lax610153.Transfer
end

-- Lax610153.Schedules
section
namespace Lax610153.Schedules
end Lax610153.Schedules
end

-- Lax610153.Pieces
section
namespace Lax610153.Pieces

open Lax610153.Definitions Lax610153.Spines Lax610153.Extensions

open Lax610153.Patterns Lax610153.Sweeps Lax610153.Shapes Lax610153.Sectors

def Covers (K : Region) (A : Finset Segment) : Prop :=
  (∀ z ∈ K, ∃ s ∈ A, z ∈ points s) ∧
  ∀ s ∈ A, ∀ t ∈ Set.Ioo s.lo s.hi, along s t ∈ K

end Lax610153.Pieces
end

-- Lax610153.Copies
section
namespace Lax610153.Copies
end Lax610153.Copies
end

-- Lax610153.Provisional
section
namespace Lax610153.Provisional

open Lax610153.Definitions Lax610153.Groups Lax610153.Panels Lax610153.Sectors

open Lax610153.Shapes Lax610153.ChainShapes Lax610153.Spines Lax610153.Extensions

open Lax610153.Schedules Lax610153.Sweeps Lax610153.Pieces Lax610153.Mixed

open Lax610153.Combs Lax610153.Copies Lax610153.Transfer Lax610153.PanelLemma

open Lax610153.Orders Lax610153.Patterns Lax610153.Atlas Lax610153.Regions

def CutBound {ι : Type} (S : ι → Segment) (A : Finset ι) (d : ℕ) (K : Region) : Prop :=
  ∃ G : Finset Segment, G.card ≤ 2 ∧ Covers K G ∧
    ∑ s ∈ G, (contacts S A s).card ≤ 12 * (d + 2)

end Lax610153.Provisional
end
