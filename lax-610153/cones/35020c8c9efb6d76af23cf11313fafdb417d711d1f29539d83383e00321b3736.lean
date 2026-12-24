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

def flag (b : Bool) : T := if b then .p .z .z else .z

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

def unary : ℕ → T
  | 0 => .z
  | n+1 => .p .z (unary n)

def binary (n : ℕ) : T :=
  if h : n = 0 then .z
  else .p (flag (decide (n%2=1))) (binary (n/2))
termination_by n
decreasing_by exact Nat.div_lt_self (Nat.pos_of_ne_zero h) (by decide)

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
end Lax610153.Definitions
end

-- Lax610153.DynamicProgram
section
namespace Lax610153.DynamicProgram
end Lax610153.DynamicProgram
end

-- Lax610153.Dissection
section
namespace Lax610153.Dissection
end Lax610153.Dissection
end

-- Lax610153.GridDescriptions
section
namespace Lax610153.GridDescriptions
end Lax610153.GridDescriptions
end

-- Lax610153.Tabulation
section
namespace Lax610153.Tabulation
end Lax610153.Tabulation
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

def encodeRat (x : ℚ) : T :=
  .p (flag (decide (x.num < 0))) (.p (binary x.num.natAbs) (binary x.den))

def encodeBox (b : Box ℚ) : T :=
  .p (encodeRat b.x.lo) (.p (encodeRat b.x.hi) (.p (encodeRat b.y.lo) (encodeRat b.y.hi)))

def encodeRows : List (Box ℚ × ℚ) → T
  | [] => .z
  | (b,x)::rest => .p (.p (encodeBox b) (encodeRat x)) (encodeRows rest)

variable {n : ℕ}

end Lax610153.BinaryTime

namespace Lax610153.BinaryTime

open Lax610153.BitTree Lax610153.BitStacks Lax610153.Computing

open Lax610153.Definitions Lax610153.Dissection Lax610153.WeightedAlgorithm

open Lax610153.Ranking Lax263307.WeightedIndependentSet

end Lax610153.BinaryTime

namespace Lax610153.BinaryTime

open Lax610153.Ranking Lax610153.Definitions Lax610153.Dissection

end Lax610153.BinaryTime
end

-- Lax610153.FastTime
section
namespace Lax610153.FastTime

open Lax610153.BitTree Lax610153.Computing Lax610153.Ranking Lax610153.Definitions

open Lax610153.BinaryTime Lax610153.WeightedAlgorithm

open Lax610153.GridDescriptions Lax610153.DynamicProgram Lax610153.Tabulation

def input {n : ℕ} (W : ℕ) (a : Bool) (B : Fin n → Box ℚ) (w : Fin n → ℚ) : T :=
  .p (unary n) (.p (flag a) (.p (unary (min (n+1) W)) (encodeRows (List.ofFn fun i => (B i,w i)))))

end Lax610153.FastTime
end
