-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Data.Finset.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.List.Dedup
import Mathlib.Data.Nat.Basic
import Mathlib.Data.Nat.Log
import Mathlib.Data.Prod.Lex
import Mathlib.Data.Rat.Cast.Order
import Mathlib.Data.Rat.Floor
import Mathlib.Data.Real.Basic
import Mathlib.Order.Interval.Set.Disjoint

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

-- Lax610153.BitDecoder
section
namespace Lax610153.BitDecoder

open Lax610153.BitTree Lax610153.Definitions

def readUnary : T → Option ℕ
  | .z => some 0
  | .p .z tail => (readUnary tail).map Nat.succ
  | .p (.p _ _) _ => none

def readFamily (n : ℕ) : T → Option (Family n)
  | .z => some ∅
  | .p index tail => do
    let k ← readUnary index
    if hk : k < n then
      let s ← readFamily n tail
      let i : Fin n := ⟨k,hk⟩
      if i ∈ s then none else some (insert i s)
    else
      none

end Lax610153.BitDecoder
end
