-- Lax dependency cone
-- Lean: v4.30.0
-- Mathlib: c5ea00351c28e24afc9f0f84379aa41082b1188f

import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Fintype.Card
import Mathlib.Data.List.FinRange
import Mathlib.Data.Set.Lattice

-- Lax979537.OrderedStructures
section
namespace Lax979537.OrderedStructures
end Lax979537.OrderedStructures
end

-- Lax979537.FixedPointSyntax
section
namespace Lax979537.FixedPointSyntax
end Lax979537.FixedPointSyntax
end

-- Lax979537.LeastFixedPoints
section
namespace Lax979537.LeastFixedPoints
end Lax979537.LeastFixedPoints
end

-- Lax979537.FixedPointSemantics
section
namespace Lax979537.FixedPointSemantics

open Lax979537.OrderedStructures Lax979537.FixedPointSyntax

open Lax979537.LeastFixedPoints

abbrev RelationEnv (n : Nat) (ρ : List Nat) :=
  (r : Fin ρ.length) → Set (Fin (ρ.get r) → Fin n)

def extend {n k : Nat} {ρ : List Nat} (R : Set (Fin k → Fin n))
    (η : RelationEnv n ρ) : RelationEnv n (k :: ρ) :=
  Fin.cons R η

end Lax979537.FixedPointSemantics
end
