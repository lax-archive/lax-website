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

abbrev Family (n : ℕ) := Finset (Fin n)

variable {n : ℕ}

end Lax610153.Definitions
end

-- Lax610153.AxisWindows
section
namespace Lax610153.AxisWindows
end Lax610153.AxisWindows
end

-- Lax610153.ShellWindows
section
noncomputable section

namespace Lax610153.ShellWindows

open Lax610153.Definitions Lax610153.Ranking Lax610153.AxisWindows

open scoped Classical

variable {n : ℕ}

def bad (v : Bool) (b : Fin n → Bool) (W : Family n) :=
  4 * (W.filter fun i => b i = v).card < W.card

def affected (A : Finset (Family n)) (v : Bool) (b : Fin n → Bool) : Family n :=
  (A.filter (bad v b)).biUnion id

end Lax610153.ShellWindows
end
