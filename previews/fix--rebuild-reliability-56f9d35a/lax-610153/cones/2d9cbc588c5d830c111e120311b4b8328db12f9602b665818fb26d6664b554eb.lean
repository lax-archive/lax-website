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

def Crosses (s : Segment) (a b c : ℝ) : Prop :=
  s.vertical = true ∧ s.level ∈ Set.Ioo a b ∧ c ∈ Set.Ioo s.lo s.hi

variable {ι : Type}

noncomputable def crossings (S : ι → Segment) (A : Finset ι) (a b c : ℝ) : Finset ι := by
  classical
  exact A.filter fun i => Crosses (S i) a b c

end Lax610153.Spines
end
