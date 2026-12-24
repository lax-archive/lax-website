-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Prod.Lex

-- Lax610153.Ranking
section
namespace Lax610153.Ranking

abbrev Key := ℚ ×ₗ (ℕ ×ₗ ℕ)

def startKey (allowTouch : Bool) (x : ℚ) (id : ℕ) : Key :=
  toLex (x, toLex ((if allowTouch then 1 else 0), id))

end Lax610153.Ranking
end
