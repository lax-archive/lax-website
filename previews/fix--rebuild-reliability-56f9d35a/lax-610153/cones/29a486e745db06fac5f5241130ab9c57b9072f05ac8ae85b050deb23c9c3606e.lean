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
import Mathlib.Order.Interval.Set.Disjoint
import Mathlib.Topology.Instances.Real.Lemmas
import Mathlib.Topology.Order.DenselyOrdered

-- Lax610153.BitTree
section
namespace Lax610153.BitTree

inductive T where
  | z
  | p (a b : T)
  deriving DecidableEq, Repr

end Lax610153.BitTree
end

-- Lax610153.BitStacks
section
namespace Lax610153.BitStacks
end Lax610153.BitStacks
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

-- Lax263307.WeightedIndependentSet
section
namespace Lax263307.WeightedIndependentSet
end Lax263307.WeightedIndependentSet
end

-- Lax610153.Definitions
section
namespace Lax610153.Definitions

open Lax610153.Ranking

def proper {α : Type} [LT α] (B : Box α) : Prop :=
  B.x.lo < B.x.hi ∧ B.y.lo < B.y.hi

variable {n : ℕ}

end Lax610153.Definitions
end

-- Lax610153.DynamicProgram
section
namespace Lax610153.DynamicProgram
end Lax610153.DynamicProgram
end

-- Lax610153.Regions
section
namespace Lax610153.Regions
end Lax610153.Regions
end

-- Lax610153.Dissection
section
namespace Lax610153.Dissection

open Lax610153.Ranking Lax610153.Definitions Lax610153.Regions

open Lax610153.DynamicProgram Lax263307.WeightedIndependentSet

variable {n : ℕ} (B : Fin n → Box ℕ) (W : ℕ)

/-- Section 3's explicit choice, for accuracy 1/k and ρ = 1/(64k). -/
def width (k : ℕ) : ℕ :=
  let m := 16 * (64 * k)
  let s := 40 * (64 * k)
  let K := (20 * s^3)^m
  let C := (m * s * K)^128
  let a := 8 * C^2 * (64 * k)
  2^(130 * a)

end Lax610153.Dissection
end

-- Lax610153.WeightedAlgorithm
section
namespace Lax610153.WeightedAlgorithm
end Lax610153.WeightedAlgorithm
end

-- Lax610153.BinaryTime
section
namespace Lax610153.BinaryTime

open Lax610153.BitTree Lax610153.Computing Lax610153.Ranking

variable {n : ℕ}

end Lax610153.BinaryTime

namespace Lax610153.BinaryTime

open Lax610153.BitTree Lax610153.BitStacks Lax610153.Computing

open Lax610153.Definitions Lax610153.Dissection Lax610153.WeightedAlgorithm

open Lax610153.Ranking Lax263307.WeightedIndependentSet

def accuracy (ε : ℚ) := max 1 ⌈1 / ε⌉₊

end Lax610153.BinaryTime

namespace Lax610153.BinaryTime

open Lax610153.Ranking Lax610153.Definitions Lax610153.Dissection

structure Instance where
  n : ℕ
  error : ℚ
  touch : Bool
  boxes : Fin n → Box ℚ
  weights : Fin n → ℚ
  positive : 0 < error
  valid : ∀ i, proper (boxes i)
  nonnegative : ∀ i, 0 ≤ weights i

def Instance.budget (i : Instance) := width (accuracy i.error)

end Lax610153.BinaryTime
end
