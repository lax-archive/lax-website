-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Fintype.Card
import Mathlib.Data.List.FinRange
import Mathlib.Data.Set.Lattice

-- Lax751879.OrderedStructures
section
namespace Lax751879.OrderedStructures
end Lax751879.OrderedStructures
end

-- Lax751879.FixedPointSyntax
section
namespace Lax751879.FixedPointSyntax
end Lax751879.FixedPointSyntax
end

-- Lax751879.LeastFixedPoints
section
namespace Lax751879.LeastFixedPoints
end Lax751879.LeastFixedPoints
end

-- Lax751879.FixedPointSemantics
section
namespace Lax751879.FixedPointSemantics

open Lax751879.OrderedStructures Lax751879.FixedPointSyntax

open Lax751879.LeastFixedPoints

abbrev RelationEnv (n : Nat) (ρ : List Nat) :=
  (r : Fin ρ.length) → Set (Fin (ρ.get r) → Fin n)

def extend {n k : Nat} {ρ : List Nat} (R : Set (Fin k → Fin n))
    (η : RelationEnv n ρ) : RelationEnv n (k :: ρ) :=
  Fin.cons R η

end Lax751879.FixedPointSemantics
end
