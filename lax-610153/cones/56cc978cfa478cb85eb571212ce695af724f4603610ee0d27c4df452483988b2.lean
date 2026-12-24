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
end Lax610153.Spines
end

-- Lax610153.Regions
section
namespace Lax610153.Regions
end Lax610153.Regions
end

-- Lax610153.Extensions
section
namespace Lax610153.Extensions
end Lax610153.Extensions
end

-- Lax610153.Lines
section
namespace Lax610153.Lines
end Lax610153.Lines
end

-- Lax610153.Mixed
section
namespace Lax610153.Mixed
end Lax610153.Mixed
end

-- Lax610153.Sectors
section
namespace Lax610153.Sectors

open Lax610153.Definitions Lax610153.Ranking Lax610153.Spines

open Lax610153.Regions Lax610153.Extensions Lax610153.Lines Lax610153.Mixed

abbrev Dir := Bool × Bool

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

open Lax610153.Definitions Lax610153.Ranking Lax610153.Extensions Lax610153.Sectors

open Lax610153.Groups Lax610153.Mixed

def coord (p : Point) (v : Bool) := if v then p.1 else p.2

end Lax610153.Patterns
end

-- Lax610153.Panels
section
namespace Lax610153.Panels
end Lax610153.Panels
end

-- Lax610153.Arms
section
namespace Lax610153.Arms
end Lax610153.Arms
end

-- Lax610153.Ports
section
namespace Lax610153.Ports
end Lax610153.Ports
end

-- Lax610153.Shapes
section
namespace Lax610153.Shapes

open Lax610153.Definitions Lax610153.Groups Lax610153.Sectors Lax610153.Patterns

open Lax610153.Mixed Lax610153.Regions

def rel (o : ℝ) (a : Bool) (x : ℝ) : ℝ := if a then x - o else o - x

def chart (o : Point) (a : Dir) (p : Point) : Point :=
  (rel o.1 a.1 p.1, rel o.2 a.2 p.2)

def band (l r : Point) : Region :=
  {p | 0 ≤ p.1 ∧ 0 ≤ p.2 ∧ p.1 ≤ r.1 ∧ p.2 ≤ r.2 ∧
    ((l.1 < r.1 ∧ l.1 ≤ p.1) ∨ (l.2 < r.2 ∧ l.2 ≤ p.2))}

end Lax610153.Shapes
end

-- Lax610153.Sweeps
section
namespace Lax610153.Sweeps

open Lax610153.Definitions Lax610153.Shapes Lax610153.Patterns

open Lax610153.Extensions Lax610153.Arms Lax610153.Panels Lax610153.Groups

def clip (l r x : ℝ) := max l (min x r)

def window (l r : Point) (f : ℝ ≃o ℝ) (t : ℝ) : Point :=
  (clip l.1 r.1 t, clip l.2 r.2 (f t))

def face (q : Point) (v : Bool) : Region :=
  {z | coord z v = coord q v ∧ coord z (!v) ∈ Set.Icc 0 (coord q (!v))}

def cut (l r q : Point) : Region :=
  interior (band l r) ∩ (face q true ∪ face q false)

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

open Lax610153.Definitions Lax610153.Shapes Lax610153.Groups Lax610153.Sectors

open Lax610153.Extensions Lax610153.Sweeps Lax610153.Patterns Lax610153.Panels

open Lax610153.Arms Lax610153.Ports Lax610153.Transfer

def formulas (f : ℝ → ℝ) : Prop :=
  ∃ S : Finset (ℝ × ℝ), ∀ t, ∃ p ∈ S, p.1 ≠ 0 ∧ f t = p.1 * t + p.2

end Lax610153.Schedules
end

-- Lax610153.Pieces
section
namespace Lax610153.Pieces

open Lax610153.Definitions Lax610153.Spines Lax610153.Extensions

open Lax610153.Patterns Lax610153.Sweeps Lax610153.Shapes Lax610153.Sectors

def crossCut (v : Bool) (l r b t s : ℝ) : Region :=
  {z | coord z v ∈ Set.Ioo l r ∧ coord z (!v) = s ∧ s ∈ Set.Ioo b t}

def moving (o : Point) (a : Dir) (l r : Point) (f : ℝ ≃o ℝ) (t : ℝ) : Region :=
  chart o a ⁻¹' cut l r (window l r f t)

end Lax610153.Pieces
end

-- Lax610153.Slices
section
namespace Lax610153.Slices

open Lax610153.Definitions Lax610153.Extensions Lax610153.Sectors

open Lax610153.Arms Lax610153.Shapes Lax610153.Patterns Lax610153.Sweeps

open Lax610153.Schedules Lax610153.Pieces

inductive Motion
| flat (v : Bool) (l r b t : ℝ)
| bent (o : Point) (a : Dir) (l r : Point) (f : ℝ ≃o ℝ)

namespace Motion

def valid : Motion → Prop
| flat _ l r b t => l < r ∧ b ≤ t
| bent _ _ l r f => l ≤ r ∧ 0 < l.1 ∧ 0 < l.2 ∧ formulas f

noncomputable def cutAt : Motion → ℝ → Region
| flat v l r b t => crossCut v l r b t
| bent o a l r f => moving o a l r f

end Motion

end Lax610153.Slices
end
