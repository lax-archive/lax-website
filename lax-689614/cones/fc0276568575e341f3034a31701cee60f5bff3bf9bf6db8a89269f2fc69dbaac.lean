-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Prod
import Mathlib.Data.Fintype.Basic
import Mathlib.Order.ConditionallyCompleteLattice.Basic
import Mathlib.Order.Lattice.Nat

-- Lax689614.ArcKayles
section
namespace Lax689614.ArcKayles
end Lax689614.ArcKayles
end

-- Lax689614.PositiveCNF
section
namespace Lax689614.PositiveCNF

structure Formula where
  nvars : ℕ
  clauses : List (Finset (Fin nvars))

end Lax689614.PositiveCNF
end

-- Lax689614.Construction
section
namespace Lax689614.Construction

open PositiveCNF

def K (φ : Formula) : ℕ := 4 * φ.nvars + 6

def R (φ : Formula) : ℕ := φ.clauses.length + 2 * φ.nvars + 2

def y (φ : Formula) (i : ℕ) : ℕ :=
  2 + 2 * φ.clauses.length + 2 * R φ + φ.nvars + i

end Lax689614.Construction
end

-- Lax689614.RegularPlay
section
namespace Lax689614.RegularPlay

open PositiveCNF Construction ArcKayles

def remainingY (φ : Formula) (S : Finset ℕ) : ℕ :=
  ((Finset.range (K φ)).filter fun i => y φ i ∈ S).card

end Lax689614.RegularPlay
end
