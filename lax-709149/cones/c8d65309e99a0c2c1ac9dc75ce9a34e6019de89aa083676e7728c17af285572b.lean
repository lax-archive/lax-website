-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Group.Defs
import Mathlib.Data.Finite.Defs
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.Sum
import Mathlib.Tactic.DeriveFintype

-- Lax709149.Types
section
namespace Lax709149.Types
end Lax709149.Types
end

-- Lax709149.RegularTerms
section
namespace Lax709149.RegularTerms

open Lax709149.Types

/-- The prefix products of a list: the `i`-th entry of the output is the product of
the first `i` entries of the input. -/
def prefixProd {M : Type} [Monoid M] (l : List M) : List M := (l.scanl (· * ·) 1).tail

end Lax709149.RegularTerms
end
