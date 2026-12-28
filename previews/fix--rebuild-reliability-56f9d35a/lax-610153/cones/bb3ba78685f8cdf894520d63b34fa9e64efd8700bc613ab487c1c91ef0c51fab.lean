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
import Mathlib.Order.Interval.Set.OrdConnectedComponent
import Mathlib.Topology.Connected.Basic
import Mathlib.Topology.Instances.Real.Lemmas
import Mathlib.Topology.Order.DenselyOrdered

-- Lax610153.ReturnComponents
section
namespace Lax610153.ReturnComponents

def component (h : ℝ ≃o ℝ) (z : ℝ) : Set ℝ :=
  {x | ∀ y ∈ Set.Icc (min z x) (max z x), h y ≠ y}

end Lax610153.ReturnComponents
end

-- Lax610153.Returns
section
namespace Lax610153.Returns

abbrev component := Lax610153.ReturnComponents.component

def block (h : ℝ ≃o ℝ) (n : ℝ → ℤ) (s : ℕ) (r : Fin s) (x : ℝ) : Set ℝ :=
  if h x = x then {x} else
    {y ∈ component h x | (n y - r.val) / (s : ℤ) = (n x - r.val) / (s : ℤ)}

end Lax610153.Returns
end

-- Lax610153.Trimming
section
namespace Lax610153.Trimming

open Lax610153.Returns

variable {s : ℕ}

def partialBlocks (h : ℝ ≃o ℝ) (n : ℝ → ℤ) (r : Fin s) (J side : Set ℝ) :=
  {x ∈ J | ∃ y ∈ block h n s r x, y ∈ side}

end Lax610153.Trimming
end
