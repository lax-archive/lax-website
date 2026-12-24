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

-- Lax610153.Definitions
section
namespace Lax610153.Definitions
end Lax610153.Definitions
end

-- Lax610153.Extensions
section
namespace Lax610153.Extensions
end Lax610153.Extensions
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
end Lax610153.Shapes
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

open Lax610153.Definitions Lax610153.Shapes Lax610153.Groups Lax610153.Sectors

open Lax610153.Extensions Lax610153.Sweeps Lax610153.Patterns Lax610153.Panels

open Lax610153.Arms Lax610153.Ports Lax610153.Transfer

def formulas (f : ℝ → ℝ) : Prop :=
  ∃ S : Finset (ℝ × ℝ), ∀ t, ∃ p ∈ S, p.1 ≠ 0 ∧ f t = p.1 * t + p.2

def piecewise (f : ℝ → ℝ) : Prop :=
  ∃ K : Finset ℝ, ∀ l r : ℝ, l < r → (∀ t ∈ Set.Ioo l r, t ∉ K) →
    ∃ m b : ℝ, m ≠ 0 ∧ ∀ x ∈ Set.Icc l r, f x = m * x + b

structure Clock (f : ℝ → ℝ) : Prop where
  bij : Function.Bijective f
  mono : StrictMono f ∨ StrictAnti f
  cont : Continuous f
  affine : formulas f

end Lax610153.Schedules
end

-- Lax610153.Copies
section
namespace Lax610153.Copies
end Lax610153.Copies
end

-- Lax610153.Transport
section
namespace Lax610153.Transport

open Lax610153.Transfer Lax610153.Schedules Lax610153.Copies

open Lax610153.Sweeps Lax610153.Extensions Lax610153.Groups

open Lax610153.Panels Lax610153.Arms

def Correspondence (f g : ℝ → ℝ) (H : Set ℝ) : Prop :=
  ∃ k : ℝ → ℝ, Clock k ∧ piecewise k ∧ (∀ t, k (f t) = g t) ∧
    Set.BijOn k (f '' H) (g '' H) ∧
    (H = ∅ ∨ ∃ a b c d : ℝ, a ≤ b ∧ c ≤ d ∧ f '' H = Set.Icc a b ∧ g '' H = Set.Icc c d)

end Lax610153.Transport
end
