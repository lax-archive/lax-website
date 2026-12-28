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

-- Lax610153.Regions
section
namespace Lax610153.Regions
end Lax610153.Regions
end

-- Lax610153.DynamicProgram
section
namespace Lax610153.DynamicProgram

open Lax610153.Definitions Lax263307.WeightedIndependentSet

abbrev Descriptions (n : ℕ) := Finset (Family n × ℕ)

variable {n : ℕ} (D : Descriptions n) (W : ℕ) (G : SimpleGraph (Fin n))
  [DecidableRel G.Adj] (w : Fin n → ℚ)

def states : Finset (Family n) := (D.image Prod.fst).filter (· ≠ ∅)

end Lax610153.DynamicProgram
end

-- Lax610153.CellGrid
section
namespace Lax610153.CellGrid

open Lax610153.Definitions Lax610153.Regions Lax610153.Ranking

abbrev Site := ℤ × ℤ

end Lax610153.CellGrid
end

-- Lax610153.GridIndex
section
namespace Lax610153.GridIndex
end Lax610153.GridIndex
end

-- Lax610153.PlaneNet
section
noncomputable section

namespace Lax610153.PlaneNet

open Lax610153.CellGrid Lax610153.GridIndex Lax610153.Definitions

open scoped Classical

def west (p : Site) : Site := (p.1-1,p.2)

def south (p : Site) : Site := (p.1,p.2-1)

end Lax610153.PlaneNet
end

-- Lax610153.GridDescriptions
section
namespace Lax610153.GridDescriptions

open Lax610153.Definitions Lax610153.Regions Lax610153.Ranking Lax610153.CellGrid

open Lax610153.PlaneNet Lax610153.DynamicProgram

def scale (n : ℕ) : ℤ := (n:ℤ)+1

def lower (n : ℕ) : ℤ := -(scale n)

def upper (n : ℕ) : ℤ := (2*n:ℤ)*scale n

def block (a b : ℤ) : Finset ℤ :=
  (Finset.range (b+1-a).toNat).image fun j : ℕ => a+(j:ℤ)

def cells (n : ℕ) : Finset Site :=
  (block (lower n) (upper n-1)).product (block (lower n) (upper n-1))

def nodes (n : ℕ) : Finset Site :=
  (block (lower n) (upper n)).product (block (lower n) (upper n))

def bit (U : Finset Site) (p : Site) : ℤ := if p ∈ U then 1 else 0

def change (U : Finset Site) (p : Site) : ℤ :=
  (bit U p - bit U (west p)) - (bit U (south p) - bit U (west (south p)))

def count (n : ℕ) (U : Finset Site) : ℕ :=
  ∑ p ∈ nodes n, (change U p).natAbs

def halo (n : ℕ) (R : Box ℕ) : Finset Site :=
  (block ((R.x.lo:ℤ)*scale n-1) ((R.x.hi:ℤ)*scale n)).product
    (block ((R.y.lo:ℤ)*scale n-1) ((R.y.hi:ℤ)*scale n))

def contained {n : ℕ} (R : Fin n → Box ℕ) (U : Finset Site) : Family n :=
  Finset.univ.filter fun i => halo n (R i) ⊆ U

abbrev Code := Finset (Site × ℤ)

def alphabet (n : ℕ) : Code := (nodes n).product (block (-2:ℤ) 2)

def decode (n : ℕ) (D : Code) : Finset Site :=
  (cells n).filter fun p => (∑ e ∈ D, if e.1 ≤ p then e.2 else 0) = 1

def codes (n : ℕ) : ℕ → Finset Code
  | 0 => {∅}
  | j+1 => insert ∅ ((alphabet n).biUnion fun e => (codes n j).image (insert e))

def describe {n : ℕ} (R : Fin n → Box ℕ) (D : Code) : Family n × ℕ :=
  let U := decode n D
  (contained R U, count n U)

def atCost {n : ℕ} (R : Fin n → Box ℕ) (j : ℕ) : Descriptions n :=
  ((codes n j).image (describe R)).filter fun e => e.1 ≠ ∅ ∧ e.2 = j

def enumerate {n : ℕ} (R : Fin n → Box ℕ) (W : ℕ) : Descriptions n :=
  (Finset.range (W+1)).biUnion (atCost R)

end Lax610153.GridDescriptions
end

-- Lax610153.Tabulation
section
namespace Lax610153.Tabulation
end Lax610153.Tabulation
end

-- Lax610153.WeightStages
section
namespace Lax610153.WeightStages

open Lax610153.Ranking Lax610153.Definitions Lax610153.Tabulation

open Lax610153.GridDescriptions

/-- One callback per table row, plus the root query. -/
def tableStageCount {n : ℕ} (D : DynamicProgram.Descriptions n) : ℕ :=
  1 + ∑ j ∈ Finset.range (n-1), ((DynamicProgram.states D).filter fun X => X.card = j+1).card

/-- Sum of the binary program allowances for rank preparation, candidate
construction, exhaustive masks, and index tie breaking. Scheduling and
tape assembly are external to this stage allowance. -/
def stageAllowance {n : ℕ} (R : Fin n → Box ℕ) (W rankPower rowPower maskPower choicePower : ℕ) : ℕ :=
  n^rankPower +
    if n < W then 2^n*(n^maskPower+n^choicePower)
    else tableStageCount (enumerate R W) *
      (n^(rowPower*W)+(n+n^(13*W))*n^choicePower)

end Lax610153.WeightStages
end
