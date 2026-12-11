-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Coloring.Vertex
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.List.Chain
import Mathlib.Data.List.OfFn
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card
import Mathlib.Tactic.DeriveFintype

-- Lax434930.PolynomialTime
section
namespace Lax434930.PolynomialTime
end Lax434930.PolynomialTime
end

-- Lax429075.Reductions
section
namespace Lax429075.Reductions
end Lax429075.Reductions
end

-- Lax528502.DisjointPaths
section
namespace Lax528502.DisjointPaths

open Lax434930.PolynomialTime Lax429075.Reductions

structure Instance where
  n : ℕ
  arc : Fin n → Fin n → Prop
  forward : ∀ u v, arc u v → u < v
  terminals : List (Fin n × Fin n)
  nonempty : terminals ≠ []
  distinct : (terminals.flatMap fun p => [p.1, p.2]).Nodup

end Lax528502.DisjointPaths
end
