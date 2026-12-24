-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Data.Fin.Basic
import Mathlib.Data.Finset.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Pairwise
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Finset.Prod
import Mathlib.Data.Finset.Sort
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Int.Interval
import Mathlib.Data.List.Dedup
import Mathlib.Data.List.Lex
import Mathlib.Data.Nat.Basic
import Mathlib.Data.Nat.Log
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

-- Lax263307.WeightedIndependentSet
section
namespace Lax263307.WeightedIndependentSet
end Lax263307.WeightedIndependentSet
end

-- Lax610153.Ranking
section
namespace Lax610153.Ranking

structure Interval (α : Type*) where
  lo : α
  hi : α

structure Box (α : Type*) where
  x : Interval α
  y : Interval α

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

-- Lax610153.BitTree
section
namespace Lax610153.BitTree

inductive T where
  | z
  | p (a b : T)
  deriving DecidableEq, Repr

end Lax610153.BitTree
end

-- Lax610153.Computing
section
namespace Lax610153.Computing

open Lax610153.BitTree

class Data (A : Type) where
  Rep : A → T → Prop

export Data (Rep)

variable {I J : Type} {A : I → Type} [∀ i, Data (A i)]

end Lax610153.Computing

namespace Lax610153.Computing

open Lax610153.BitTree

end Lax610153.Computing

namespace Lax610153.Computing

end Lax610153.Computing
end

-- Lax610153.CodeLength
section
namespace Lax610153.CodeLength

open Lax610153.BitTree Lax610153.Computing

class Width (A : Type) where
  len : A → ℕ

export Width (len)

end Lax610153.CodeLength
end

-- Lax610153.DynamicProgram
section
namespace Lax610153.DynamicProgram

open Lax610153.Definitions Lax263307.WeightedIndependentSet

abbrev Descriptions (n : ℕ) := Finset (Family n × ℕ)

variable {n : ℕ} (D : Descriptions n) (W : ℕ) (G : SimpleGraph (Fin n))
  [DecidableRel G.Adj] (w : Fin n → ℚ)

end Lax610153.DynamicProgram
end

-- Lax610153.GridDescriptions
section
namespace Lax610153.GridDescriptions
end Lax610153.GridDescriptions
end

-- Lax610153.Tabulation
section
namespace Lax610153.Tabulation

open Finset Lax610153.Definitions Lax610153.DynamicProgram

abbrev Table (n : ℕ) := Finset (Family n × Family n)

variable {n : ℕ} (D : Descriptions n) (W : ℕ) (G : SimpleGraph (Fin n))
  [DecidableRel G.Adj] (w : Fin n → ℚ)

end Lax610153.Tabulation
end

-- Lax610153.WeightStages
section
namespace Lax610153.WeightStages

open Lax610153.Ranking Lax610153.Definitions Lax610153.Tabulation

open Lax610153.GridDescriptions

def tableInput {n : ℕ} (W : ℕ) (R : Fin n → Box ℕ) (T : Table n) (X : Family n) :=
  (n, W, List.ofFn R, T, X)

def controlInput {n : ℕ} (W : ℕ) (R : Fin n → Box ℕ) (T : Table n)
    (X : Family n) (layer : ℕ) (winner : Family n) :=
  (tableInput W R T X, layer, winner)

end Lax610153.WeightStages
end
