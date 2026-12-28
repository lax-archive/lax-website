-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Fintype.Powerset

-- Lax496464.FlowShop
section
namespace Lax496464.FlowShop
end Lax496464.FlowShop

namespace Lax496464.FlowShop.Instance
end Lax496464.FlowShop.Instance
end

-- Lax496464.WordEncoding
section
namespace Lax496464.WordEncoding

open Lax496464.FlowShop Lax496464.FlowShop.Instance

/-- The number of jobs declared by a word: its first entry. -/
def jobCount (x : List ℕ) : ℕ := x.getD 0 0

/-- The threshold of a decision instance: the entry following the four blocks. -/
def threshold (x : List ℕ) : ℕ := x.getD (2 + 4 * jobCount x) 0

end Lax496464.WordEncoding
end
