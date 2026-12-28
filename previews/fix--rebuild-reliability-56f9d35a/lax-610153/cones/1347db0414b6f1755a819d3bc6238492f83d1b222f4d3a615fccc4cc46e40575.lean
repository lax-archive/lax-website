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
import Mathlib.Order.Interval.Set.Disjoint
import Mathlib.Topology.Connected.Basic
import Mathlib.Topology.Instances.Real.Lemmas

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

variable {n : ℕ}

end Lax610153.Definitions
end

-- Lax610153.LinkChains
section
noncomputable section

namespace Lax610153.LinkChains

open Lax610153.Definitions

def simpleChain (n : ℕ) (x : ℕ → Point) :=
  (∀ i < n, x i ≠ x (i+1)) ∧
  ∀ i j, i < j → j < n → ∀ p ∈ Set.uIcc (x i) (x (i+1)),
    p ∈ Set.uIcc (x j) (x (j+1)) → j = i+1 ∧ p = x j

end Lax610153.LinkChains
end
