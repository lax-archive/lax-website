-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finite.Prod
import Mathlib.Data.Finite.Sum
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Image
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card
import Mathlib.Logic.Equiv.Basic
import Mathlib.SetTheory.Cardinal.Finite

-- Lax956329.PermutationCovers
section
namespace Lax956329.PermutationCovers
end Lax956329.PermutationCovers
end

-- Lax956329.SheetPrefixes
section
namespace Lax956329.SheetPrefixes

/-- Part zero is the prefix. Singleton sheet $i$ has positive part label $i+1$. -/
def part (q i : ℕ) : ℕ := if i < q then 0 else i+1

end Lax956329.SheetPrefixes
end

-- Lax956329.Instances
section
namespace Lax956329.Instances
end Lax956329.Instances
end

-- Lax956329.CoverPass
section
namespace Lax956329.CoverPass

open PermutationCovers SheetPrefixes Instances

def label {V : Type} {r : ℕ} (p : V → ℕ) (x : V × Fin r) : V × ℕ := (x.1,part (p x.1) x.2.val)

end Lax956329.CoverPass
end
