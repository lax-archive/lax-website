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

-- Lax610153.BitTree
section
namespace Lax610153.BitTree

inductive T where
  | z
  | p (a b : T)
  deriving DecidableEq, Repr

def size : T → ℕ
  | .z => 1
  | .p a b => 1 + size a + size b

inductive Prog where
  | skip
  | zero
  | fst
  | snd
  | comp (f g : Prog)
  | pair (f g : Prog)
  | test (c y n : Prog)
  | loop (body : Prog)
  deriving Repr

/-- Time is a budget. Only the two projections require a nonleaf.
A conditional is strict in the guard and runs just the selected branch. -/
inductive Eval : Prog → T → T → ℕ → Prop where
  | skip (x) : Eval .skip x x (size x + 1)
  | zero (x) : Eval .zero x .z (size x + 1)
  | fst (a b) : Eval .fst (.p a b) a (size a + size b + 2)
  | snd (a b) : Eval .snd (.p a b) b (size a + size b + 2)
  | comp {f g x y out i j} : Eval f x y i → Eval g y out j → Eval (.comp f g) x out (i+j+1)
  | pair {f g x a b i j} : Eval f x a i → Eval g x b j →
      Eval (.pair f g) x (.p a b) (i+j+size x+size a+size b+1)
  | yes {c y n x a b out i j} : Eval c x (.p a b) i → Eval y x out j →
      Eval (.test c y n) x out (i+j+size x+size (.p a b)+1)
  | no {c y n x out i j} : Eval c x .z i → Eval n x out j →
      Eval (.test c y n) x out (i+j+size x+size .z+1)
  | stop {f x out i} : Eval f x (.p .z out) i → Eval (.loop f) x out (i+1)
  | more {f x y out i j} : Eval f x (.p (.p .z .z) y) i → Eval (.loop f) y out j →
      Eval (.loop f) x out (i+j+1)
  | weaken {f x y i j} : Eval f x y i → i ≤ j → Eval f x y j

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

-- Lax263307.WeightedIndependentSet
section
namespace Lax263307.WeightedIndependentSet
end Lax263307.WeightedIndependentSet
end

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

-- Lax610153.CodeLength
section
namespace Lax610153.CodeLength

open Lax610153.BitTree Lax610153.Computing

class Width (A : Type) where
  len : A → ℕ

export Width (len)

end Lax610153.CodeLength
end

-- Lax610153.FastLift
section
namespace Lax610153.FastLift
end Lax610153.FastLift
end

-- Lax610153.DynamicProgram
section
namespace Lax610153.DynamicProgram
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
end Lax610153.Tabulation
end

-- Lax610153.WeightStages
section
namespace Lax610153.WeightStages
end Lax610153.WeightStages
end

-- Lax610153.StageGuarantee
section
namespace Lax610153.StageGuarantee

open Lax610153.Definitions Lax610153.Ranking Lax610153.FastLift

open Lax263307.WeightedIndependentSet

open Lax610153.WeightStages Lax610153.GridDescriptions

open Lax610153.BitTree Lax610153.Computing Lax610153.Tabulation

open Lax610153.DynamicProgram

/-- A binary stage, including size bounds for both its tapes. -/
def StageTime {A B : Type} [Data A] [Data B] (p : Prog) (ticks : ℕ) (x : A) (y : B) : Prop :=
  ∀ t, Rep x t → ∃ out, Rep y out ∧ Eval p t out ticks ∧
    Lax610153.BitTree.size t + Lax610153.BitTree.size out ≤ 2*ticks

end Lax610153.StageGuarantee
end
